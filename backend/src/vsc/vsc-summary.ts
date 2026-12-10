/**
 * The VSC register worked out from what was recorded: progress day by day,
 * the columns done on days nobody reported, the days lost and to whom, and
 * where the record itself is thin. Pure, so the API, the report and the AI
 * vault all read the same numbers.
 */
import type { VscCause, VscParty } from './vsc.entity'

export interface WorkIn {
  scopeColumns: number
  scopeMetres: number | null
  nominalLengthM: number
  scopeGroupTests: number
  scopeSingleTests: number
  trialsOn: string | null
  startedOn: string | null
  completedOn: string | null
}

export interface DailyIn {
  workDate: string
  entryKind: 'report' | 'notice'
  dayCols: number
  nightCols: number
  cumulativeReported: number | null
  cause: VscCause | null
  party: VscParty | null
  corrections: string[]
}

export interface ColumnIn {
  label: string
  isTrial: boolean
  columnNo: number | null
  installedOn: string | null
  dateNote: string | null
  lengthM: number | null
  stoneM3: number | null
}

export interface TestIn {
  code: string
  kind: 'group' | 'single'
  status: 'results' | 'no_results' | 'not_recorded'
  signatures: { keller: boolean | null; kipl: boolean | null; ueed: boolean | null } | null
}

export type DayKind = 'report' | 'notice' | 'no_report'

export interface ProgressDay {
  date: string
  kind: DayKind
  day: number | null
  night: number | null
  total: number | null
  /** Columns done to the end of this day; null inside a stretch nobody reported. */
  cumulative: number | null
  cause: VscCause | null
  party: VscParty | null
  /** Inside a stretch where columns were done but no report was posted. */
  unreported: boolean
}

export interface UnreportedPeriod {
  from: string
  to: string
  days: number
  columns: number
  /** 'gap' between two reports, or 'after' the last one up to completion. */
  kind: 'gap' | 'after'
}

export interface CauseTally {
  cause: VscCause
  days: number
  dates: string[]
  columns: number
  /** Columns below a typical day, summed: an estimate, said as one. */
  shortfall: number
}

export interface PartyTally {
  party: VscParty | 'unassigned'
  days: number
  shortfall: number
}

export interface VscSummary {
  scope: { columns: number; metres: number | null; groupTests: number; singleTests: number }
  done: { columns: number; reportedColumns: number; unreportedColumns: number; nominalMetres: number; percent: number; complete: boolean }
  dates: {
    trialsOn: string | null
    startedOn: string | null
    lastReport: string | null
    completedOn: string | null
    calendarDays: number
    reports: number
    notices: number
    workingDays: number
    silentDays: string[]
  }
  shifts: { day: number; night: number; nightShare: number | null }
  pace: { average: number | null; typical: number | null; best: { date: string; total: number } | null }
  days: ProgressDay[]
  unreported: UnreportedPeriod[]
  causes: CauseTally[]
  parties: PartyTally[]
  columns: {
    total: number
    dated: number
    undated: number
    undatedRanges: string[]
    flagged: number
    trials: number
    trialMetres: number
    measured: number
    measuredMetres: number
    measuredStoneM3: number
  }
  tests: {
    group: { scope: number; done: number; withResults: number }
    single: { scope: number; done: number; withResults: number }
    unsigned: string[]
  }
  anomalies: string[]
  checks: string[]
}

const r1 = (n: number) => Math.round(n * 10) / 10
const r2 = (n: number) => Math.round(n * 100) / 100

const MONTHS = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec']
/** 2026-09-12 → "12 Sep 2026". */
export function longDate(iso: string | null | undefined) {
  if (!iso) return 'not recorded'
  const [y, m, d] = iso.slice(0, 10).split('-').map(Number)
  return `${d} ${MONTHS[m - 1]} ${y}`
}
/** "on 24 Sep 2026", or "between 29 Sep and 3 Oct 2026". */
export function period(from: string, to: string) {
  if (from === to) return `on ${longDate(from)}`
  const a = longDate(from), b = longDate(to)
  return from.slice(0, 4) === to.slice(0, 4) ? `between ${a.slice(0, -5)} and ${b}` : `between ${a} and ${b}`
}

export function addDays(date: string, n: number): string {
  const d = new Date(`${date}T00:00:00Z`)
  d.setUTCDate(d.getUTCDate() + n)
  return d.toISOString().slice(0, 10)
}

export function daysBetween(from: string, to: string): number {
  return Math.round((Date.parse(`${to}T00:00:00Z`) - Date.parse(`${from}T00:00:00Z`)) / 86_400_000)
}

export function median(xs: number[]): number | null {
  if (!xs.length) return null
  const s = [...xs].sort((a, b) => a - b)
  const m = Math.floor(s.length / 2)
  return s.length % 2 ? s[m] : (s[m - 1] + s[m]) / 2
}

/** 1, 2, 3, 7, 9, 10 → ['1–3', '7', '9–10'] */
export function ranges(ns: number[]): string[] {
  const s = [...new Set(ns)].sort((a, b) => a - b)
  const out: string[] = []
  let start: number | null = null
  let prev: number | null = null
  for (const n of s) {
    if (start === null) { start = prev = n; continue }
    if (n === (prev as number) + 1) { prev = n; continue }
    out.push(start === prev ? String(start) : `${start}–${prev}`)
    start = prev = n
  }
  if (start !== null) out.push(start === prev ? String(start) : `${start}–${prev}`)
  return out
}

/** A day lost in full counts the whole typical day; a short day, what it fell short by. */
function shortfallOf(total: number, typical: number | null) {
  return typical == null ? 0 : Math.max(0, typical - total)
}

export function vscSummary(work: WorkIn, logs: DailyIn[], columns: ColumnIn[], tests: TestIn[]): VscSummary {
  const sorted = [...logs].sort((a, b) => a.workDate.localeCompare(b.workDate))
  const byDate = new Map(sorted.map(l => [l.workDate, l]))
  const reports = sorted.filter(l => l.entryKind === 'report')
  const first = work.startedOn ?? sorted[0]?.workDate ?? null
  const lastReport = reports.length ? reports[reports.length - 1].workDate : null
  const end = [work.completedOn, sorted[sorted.length - 1]?.workDate].filter(Boolean).sort().pop() ?? null

  const days: ProgressDay[] = []
  const unreported: UnreportedPeriod[] = []
  const anomalies: string[] = []
  let cumulative = 0
  let lastKnown: string | null = null   // the last day whose running total is known
  if (first && end) {
    for (let d = first; d <= end; d = addDays(d, 1)) {
      const log = byDate.get(d)
      if (!log) { days.push({ date: d, kind: 'no_report', day: null, night: null, total: null, cumulative, cause: null, party: null, unreported: false }); continue }
      const total = log.dayCols + log.nightCols
      let upTo = cumulative + total
      if (log.entryKind === 'report' && log.cumulativeReported != null) {
        const missing = log.cumulativeReported - cumulative - total
        if (missing > 0) {
          // Columns were done on the days between the last known total and this report.
          const from = lastKnown ? addDays(lastKnown, 1) : first
          const to = addDays(d, -1)
          if (from <= to) {
            unreported.push({ from, to, days: daysBetween(from, to) + 1, columns: missing, kind: 'gap' })
            for (const x of days) if (x.date >= from && x.date <= to) { x.unreported = true; x.cumulative = null }
          } else {
            anomalies.push(`${d}: the running total jumps by ${missing} more than the day's shifts, with no day missing before it.`)
          }
        } else if (missing < 0) {
          anomalies.push(`${d}: the running total (${log.cumulativeReported}) is ${-missing} below the previous total plus the day's shifts.`)
        }
        upTo = log.cumulativeReported
      }
      cumulative = upTo
      lastKnown = d
      days.push({ date: d, kind: log.entryKind, day: log.dayCols, night: log.nightCols, total, cumulative, cause: log.cause, party: log.party, unreported: false })
    }
  }

  // Columns announced done after the last report: never reported day by day.
  if (work.completedOn && lastKnown && work.completedOn > lastKnown && cumulative < work.scopeColumns) {
    const from = addDays(lastKnown, 1)
    const missing = work.scopeColumns - cumulative
    unreported.push({ from, to: work.completedOn, days: daysBetween(from, work.completedOn) + 1, columns: missing, kind: 'after' })
    for (const x of days) if (x.date >= from) { x.unreported = true; x.cumulative = null }
    const last = days[days.length - 1]
    if (last) last.cumulative = work.scopeColumns
    cumulative = work.scopeColumns
  }

  const reportedColumns = reports.reduce((s, l) => s + l.dayCols + l.nightCols, 0)
  const unreportedColumns = unreported.reduce((s, p) => s + p.columns, 0)
  const doneColumns = cumulative
  const dayTotal = reports.reduce((s, l) => s + l.dayCols, 0)
  const nightTotal = reports.reduce((s, l) => s + l.nightCols, 0)

  const working = reports.filter(l => l.dayCols + l.nightCols > 0)
  const clean = working.filter(l => !l.cause && l.dayCols > 0 && l.nightCols > 0).map(l => l.dayCols + l.nightCols)
  const typical = median(clean)
  const best = working.reduce<{ date: string; total: number } | null>((b, l) => {
    const t = l.dayCols + l.nightCols
    return !b || t > b.total ? { date: l.workDate, total: t } : b
  }, null)

  const causeMap = new Map<VscCause, CauseTally>()
  const partyMap = new Map<VscParty | 'unassigned', PartyTally>()
  for (const l of sorted) {
    if (!l.cause) continue
    const total = l.dayCols + l.nightCols
    const short = shortfallOf(total, typical)
    const c = causeMap.get(l.cause) ?? { cause: l.cause, days: 0, dates: [], columns: 0, shortfall: 0 }
    c.days++; c.dates.push(l.workDate); c.columns += total; c.shortfall += short
    causeMap.set(l.cause, c)
    const key = l.party ?? 'unassigned'
    const p = partyMap.get(key) ?? { party: key, days: 0, shortfall: 0 }
    p.days++; p.shortfall += short
    partyMap.set(key, p)
  }
  const causes = [...causeMap.values()].map(c => ({ ...c, shortfall: Math.round(c.shortfall) })).sort((a, b) => b.days - a.days || b.shortfall - a.shortfall)
  const parties = [...partyMap.values()].map(p => ({ ...p, shortfall: Math.round(p.shortfall) })).sort((a, b) => b.days - a.days)

  const silentDays = days.filter(d => d.kind === 'no_report' && !d.unreported).map(d => d.date)

  const production = columns.filter(c => !c.isTrial)
  const trials = columns.filter(c => c.isTrial)
  const undated = production.filter(c => !c.installedOn)
  const measured = production.filter(c => c.lengthM != null)
  const columnStats = {
    total: production.length,
    dated: production.length - undated.length,
    undated: undated.length,
    undatedRanges: ranges(undated.map(c => c.columnNo).filter((n): n is number => n != null)),
    flagged: production.filter(c => c.dateNote).length,
    trials: trials.length,
    trialMetres: r2(trials.reduce((s, c) => s + (c.lengthM ?? 0), 0)),
    measured: measured.length,
    measuredMetres: r2(measured.reduce((s, c) => s + (c.lengthM ?? 0), 0)),
    measuredStoneM3: r2(measured.reduce((s, c) => s + (c.stoneM3 ?? 0), 0)),
  }

  const tally = (kind: 'group' | 'single', scope: number) => {
    const t = tests.filter(x => x.kind === kind)
    return { scope, done: t.filter(x => x.status !== 'not_recorded').length, withResults: t.filter(x => x.status === 'results').length }
  }
  const unsigned = tests.filter(t => t.signatures && (t.signatures.kipl === false || t.signatures.ueed === false)).map(t => t.code)
  const testStats = { group: tally('group', work.scopeGroupTests), single: tally('single', work.scopeSingleTests), unsigned }

  const checks: string[] = []
  if (unreportedColumns > 0) {
    checks.push(`${unreportedColumns} columns were done on days with no daily report (${unreported.map(p => `${p.columns} ${period(p.from, p.to)}`).join('; ')}).`)
  }
  if (columnStats.undated > 0) checks.push(`${columnStats.undated} of ${columnStats.total} columns are never named in a report, so they have no date.`)
  if (columnStats.flagged > 0) checks.push(`${columnStats.flagged} columns are named in more than one report, or in a report that cannot be right; the note on each says which date is used.`)
  const corrected = sorted.filter(l => l.corrections.length > 0).length
  if (corrected > 0) checks.push(`${corrected} daily reports needed reading: typing errors in column numbers or the report's own arithmetic. Each one says what was read.`)
  if (columnStats.measured < columnStats.total) {
    checks.push(columnStats.measured === 0
      ? 'No column has been entered from the signed daily sheets yet: every length is the nominal 6.1 m, not a measurement.'
      : `${columnStats.measured} of ${columnStats.total} columns are entered from the signed daily sheets; the rest are at the nominal length.`)
  }
  for (const [kind, s] of [['group', testStats.group], ['single', testStats.single]] as const) {
    if (s.done < s.scope) checks.push(`${s.scope - s.done} of ${s.scope} ${kind} load tests are not in the record at all.`)
    if (s.withResults < s.done) checks.push(`${s.done - s.withResults} ${kind} load test${s.done - s.withResults === 1 ? '' : 's'} done without the readings on record.`)
  }
  if (unsigned.length) checks.push(`Load test sheet not signed by KIPL or UEED: ${unsigned.join(', ')}.`)

  return {
    scope: { columns: work.scopeColumns, metres: work.scopeMetres, groupTests: work.scopeGroupTests, singleTests: work.scopeSingleTests },
    done: {
      columns: doneColumns,
      reportedColumns,
      unreportedColumns,
      nominalMetres: r1(doneColumns * work.nominalLengthM),
      percent: work.scopeColumns ? Math.round((doneColumns / work.scopeColumns) * 1000) / 10 : 0,
      complete: doneColumns >= work.scopeColumns,
    },
    dates: {
      trialsOn: work.trialsOn,
      startedOn: first,
      lastReport,
      completedOn: work.completedOn,
      calendarDays: first && end ? daysBetween(first, end) + 1 : 0,
      reports: reports.length,
      notices: sorted.length - reports.length,
      workingDays: working.length,
      silentDays,
    },
    shifts: { day: dayTotal, night: nightTotal, nightShare: dayTotal + nightTotal ? Math.round((nightTotal / (dayTotal + nightTotal)) * 1000) / 1000 : null },
    pace: { average: working.length ? r1(reportedColumns / working.length) : null, typical, best },
    days,
    unreported,
    causes,
    parties,
    columns: columnStats,
    tests: testStats,
    anomalies,
    checks,
  }
}
