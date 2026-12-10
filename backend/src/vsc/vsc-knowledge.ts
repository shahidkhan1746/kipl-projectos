/**
 * The VSC register as text for the AI vault: one document for the work as a
 * whole, one per daily report, load test and incident. Dates are written out
 * in full and site times in IST, so a question like "how many columns on
 * 12 Sep, and why so few?" finds its answer and its source.
 */
import { longDate, period, type VscSummary } from './vsc-summary'

export interface KnowledgeDoc { sourceId: string; sourceType: string; sourceName: string; text: string; projectId: string }

const CAUSE: Record<string, string> = {
  stone_supply: 'stone supply', keller_plant: "contractor's plant breakdown", load_test: 'load test', platform: 'working platform',
  setup: 'site set-up', weather: 'weather', site_issue: 'site issue', other: 'other',
}
const ORG: Record<string, string> = { kipl: 'KIPL', keller: 'Keller', ueed: 'UEED', lcma: 'LCMA', irma: 'IRMA' }
const PARTY: Record<string, string> = { kipl: 'KIPL', keller: 'the contractor (Keller)', neutral: 'neither side', disputed: 'disputed between KIPL and the contractor', unassigned: 'not yet decided' }

export { longDate }

/** A stored instant as the site clock read it, built from parts so no locale's month names creep in. */
function siteParts(at: Date | string) {
  const parts = new Intl.DateTimeFormat('en-CA', {
    timeZone: 'Asia/Kolkata', year: 'numeric', month: '2-digit', day: '2-digit', hour: '2-digit', minute: '2-digit', hourCycle: 'h23',
  }).formatToParts(new Date(at))
  const get = (t: string) => parts.find(p => p.type === t)?.value ?? ''
  return { date: `${get('year')}-${get('month')}-${get('day')}`, time: `${get('hour')}:${get('minute')}` }
}
export function siteTime(at: Date | string | null | undefined) {
  if (!at) return 'time not recorded'
  const p = siteParts(at)
  return `${longDate(p.date)}, ${p.time} IST`
}
/** The site's date for an instant: a message at 00:30 IST belongs to that day, not the UTC one before. */
export const siteDate = (at: Date | string) => siteParts(at).date

const n = (x: number | null | undefined, unit = '') => (x == null ? 'not recorded' : `${x}${unit}`)

export interface WorkRow { id: string; projectId: string; name: string; contractor: string | null; scopeColumns: number; scopeMetres: number | null; nominalLengthM: number; diameterMm: number | null; cutOffLevel: number | null; method: string | null; completionNote: string | null }
export interface DailyRow { id: string; projectId: string; workDate: string; entryKind: string; dayCols: number; nightCols: number; cumulativeReported: number | null; cause: string | null; party: string | null; remarks: string | null; corrections: string[]; sourceText: string | null; sourcePostedAt: Date | string | null; sourceSender: string | null }
export interface TestRow { id: string; projectId: string; code: string; kind: string; pointConfirmedOn: string | null; startedAt: Date | string | null; completedOn: string | null; designLoadT: number | null; stages: Array<{ label: string; theoreticalT: number | null; actualT: number | null; holdMin: number | null; settlementMm: number | null }>; maxSettlementMm: number | null; netSettlementMm: number | null; reboundMm: number | null; status: string; resultNote: string | null; signatures: { keller: boolean | null; kipl: boolean | null; ueed: boolean | null } | null }
export interface EventRow { id: string; projectId: string; occurredAt: Date | string; kind: string; raisedBy: string | null; author: string | null; title: string; detail: string | null; party: string | null; status: string; followUp: string | null; sourceText: string | null }

export function workDoc(w: WorkRow, s: VscSummary): KnowledgeDoc {
  const lines = [
    `Vibro stone column (VSC) ground improvement: ${w.name}. Contractor: ${(w.contractor ?? 'not recorded').replace(/\.$/, '')}.`,
    `Scope: ${w.scopeColumns} columns, ${n(w.scopeMetres, ' m')} (nominal ${w.nominalLengthM} m each), ${n(w.diameterMm, ' mm')} diameter, cut-off level ${w.cutOffLevel != null ? w.cutOffLevel.toFixed(3) : 'not recorded'}, ${(w.method ?? 'method not recorded').toLowerCase()}. Load tests in scope: ${s.scope.groupTests} group, ${s.scope.singleTests} single.`,
    `Trial columns: ${longDate(s.dates.trialsOn)} (${s.columns.trials} columns, ${s.columns.trialMetres} m measured). Production started ${longDate(s.dates.startedOn)}; last daily report ${longDate(s.dates.lastReport)}; completed ${longDate(s.dates.completedOn)}.${w.completionNote ? ' ' + w.completionNote : ''}`,
    `Columns done: ${s.done.columns} of ${s.scope.columns} (${s.done.percent}%), ${s.done.nominalMetres} m at the nominal length. Reported day by day: ${s.done.reportedColumns}. Done on days with no report: ${s.done.unreportedColumns}${s.unreported.length ? ' (' + s.unreported.map(p => `${p.columns} ${period(p.from, p.to)}`).join('; ') + ')' : ''}.`,
    `Daily reports: ${s.dates.reports}, plus ${s.dates.notices} notices of no VSC work, over ${s.dates.calendarDays} calendar days. Days with no report and no columns: ${s.dates.silentDays.map(longDate).join(', ') || 'none'}.`,
    `Shifts (reported days): day ${s.shifts.day} columns, night ${s.shifts.night}${s.shifts.nightShare != null ? ` (night ${Math.round(s.shifts.nightShare * 100)}%)` : ''}. Average ${n(s.pace.average)} columns per working day; a typical full day ${n(s.pace.typical)}; best day ${s.pace.best ? `${longDate(s.pace.best.date)} with ${s.pace.best.total}` : 'not recorded'}.`,
    `Days lost or short, by cause: ${s.causes.map(c => `${CAUSE[c.cause] ?? c.cause} ${c.days} day${c.days === 1 ? '' : 's'} (${c.dates.map(longDate).join(', ')}; about ${c.shortfall} columns below a typical day)`).join('; ') || 'none recorded'}.`,
    `Put down to: ${s.parties.map(p => `${PARTY[p.party] ?? p.party} ${p.days} day${p.days === 1 ? '' : 's'} (about ${p.shortfall} columns)`).join('; ') || 'none recorded'}.`,
    `Columns with no date (never named in a report): ${s.columns.undated}${s.columns.undatedRanges.length ? ': ' + s.columns.undatedRanges.join(', ') : ''}. Entered from signed sheets: ${s.columns.measured} of ${s.columns.total} (${s.columns.measuredMetres} m, ${s.columns.measuredStoneM3} m³ stone).`,
    `Load tests: group ${s.tests.group.done} of ${s.tests.group.scope} done, ${s.tests.group.withResults} with readings on record; single ${s.tests.single.done} of ${s.tests.single.scope} done, ${s.tests.single.withResults} with readings.`,
    `Gaps in the record: ${s.checks.join(' ') || 'none'}`,
  ]
  return { sourceId: `vsc_work_${w.id}`, sourceType: 'vsc_work', sourceName: `VSC ground improvement: overview (${w.contractor ?? 'contractor'})`, text: lines.join('\n'), projectId: w.projectId }
}

export function dailyDoc(d: DailyRow, scope: number, nominal: number, labels: string[]): KnowledgeDoc {
  const total = d.dayCols + d.nightCols
  const head = d.entryKind === 'notice'
    ? `VSC notice for ${longDate(d.workDate)}: no stone columns that day.`
    : `VSC daily report for ${longDate(d.workDate)}: ${total} stone columns (day shift ${d.dayCols}, night shift ${d.nightCols}), ${Math.round(total * nominal * 10) / 10} m at the nominal ${nominal} m. Running total ${n(d.cumulativeReported)} of ${scope}.`
  const lines = [
    head,
    d.cause ? `Low output: ${CAUSE[d.cause] ?? d.cause}; put down to ${PARTY[d.party ?? 'unassigned'] ?? d.party}.` : null,
    d.remarks ? `Remarks: ${d.remarks}` : null,
    labels.length ? `Columns first named in this report (${labels.length}): ${labels.join(', ')}.` : null,
    d.corrections.length ? `Read with corrections: ${d.corrections.join(' ')}` : null,
    `Source: WhatsApp message from ${d.sourceSender ?? 'the contractor'}, ${siteTime(d.sourcePostedAt)}.`,
    d.sourceText ? `Original text:\n${d.sourceText}` : null,
  ].filter(Boolean)
  return { sourceId: `vsc_daily_${d.id}`, sourceType: 'vsc_daily', sourceName: `VSC daily report: ${longDate(d.workDate)}`, text: lines.join('\n'), projectId: d.projectId }
}

export function testDoc(t: TestRow): KnowledgeDoc {
  const kind = t.kind === 'group' ? 'group (routine group plate load test)' : 'single (routine single column load test)'
  const sig = t.signatures ? `Sheet signatures: Keller ${t.signatures.keller ? 'signed' : 'blank'}, KIPL ${t.signatures.kipl ? 'signed' : 'blank'}, UEED ${t.signatures.ueed ? 'signed' : 'blank'}.` : null
  const lines = [
    `VSC load test ${t.code}: ${kind}. Status: ${t.status === 'results' ? 'readings on record' : t.status === 'no_results' ? 'done, readings not on record' : 'not in the record'}.`,
    t.pointConfirmedOn ? `Test point confirmed by UEED on ${longDate(t.pointConfirmedOn)}.` : null,
    t.startedAt ? `Started ${siteTime(t.startedAt)}.` : null,
    t.completedOn ? `Completed ${longDate(t.completedOn)}.` : null,
    t.designLoadT != null ? `Design (100%) load ${t.designLoadT} t.` : null,
    t.stages.length ? `Stages: ${t.stages.map(s => `${s.label}: ${s.actualT ?? s.theoreticalT ?? '?'} t, held ${s.holdMin ?? '?'} min, settlement ${s.settlementMm ?? '?'} mm`).join('; ')}.` : null,
    t.maxSettlementMm != null ? `Maximum (gross) settlement ${t.maxSettlementMm} mm.` : null,
    t.netSettlementMm != null ? `Net settlement ${t.netSettlementMm} mm, rebound ${n(t.reboundMm, ' mm')}.` : null,
    sig,
    t.resultNote ? `Notes: ${t.resultNote}` : null,
  ].filter(Boolean)
  return { sourceId: `vsc_test_${t.id}`, sourceType: 'vsc_test', sourceName: `VSC load test ${t.code}`, text: lines.join('\n'), projectId: t.projectId }
}

export function eventDoc(e: EventRow): KnowledgeDoc {
  const lines = [
    `VSC ${e.kind} on ${siteTime(e.occurredAt)}: ${e.title}.`,
    [`Raised by ${e.author ?? (e.raisedBy ? ORG[e.raisedBy] ?? e.raisedBy : 'not recorded')}.`, e.party ? `Put down to ${PARTY[e.party] ?? e.party}.` : null, `Status: ${e.status}.`].filter(Boolean).join(' '),
    e.detail ? e.detail : null,
    e.followUp ? `Follow-up: ${e.followUp}` : null,
    e.sourceText ? `Original text:\n${e.sourceText}` : null,
  ].filter(Boolean)
  return { sourceId: `vsc_event_${e.id}`, sourceType: 'vsc_event', sourceName: `VSC ${e.kind}: ${e.title} (${longDate(siteDate(e.occurredAt))})`, text: lines.join('\n'), projectId: e.projectId }
}
