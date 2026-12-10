/**
 * Words and numbers for the VSC register and its report, and the reader for
 * rows copied out of the contractor's signed daily sheets.
 */
import type { MeasurementRow, VscCause, VscEventStatus, VscParty, VscTestStatus } from '@/api/vsc.api'

export const CAUSE_LABEL: Record<VscCause, string> = {
  stone_supply: 'Stone supply',
  keller_plant: 'Contractor plant breakdown',
  load_test: 'Load test',
  platform: 'Working platform',
  setup: 'Site set-up',
  weather: 'Weather',
  site_issue: 'Site issue',
  other: 'Other / not given',
}
export const CAUSES = Object.keys(CAUSE_LABEL) as VscCause[]

export const PARTY_LABEL: Record<VscParty | 'unassigned', string> = {
  kipl: 'KIPL',
  keller: 'Keller',
  neutral: 'Neither side',
  disputed: 'Disputed',
  unassigned: 'Not decided',
}
export const PARTIES: VscParty[] = ['kipl', 'keller', 'neutral', 'disputed']

export const EVENT_KIND_LABEL: Record<string, string> = {
  instruction: 'Instruction', incident: 'Incident', notice: 'Notice', visit: 'Visit', approval: 'Approval', milestone: 'Milestone',
  commercial: 'Commercial', safety: 'Safety', dispute: 'Dispute', document: 'Document', inspection: 'Inspection', meeting: 'Meeting',
}
export const ORG_LABEL: Record<string, string> = { kipl: 'KIPL', keller: 'Keller', ueed: 'UEED', lcma: 'LCMA', irma: 'IRMA' }
export const EVENT_STATUS_LABEL: Record<VscEventStatus, string> = { open: 'Open', closed: 'Closed', info: 'For the record' }
export const TEST_STATUS_LABEL: Record<VscTestStatus, string> = { results: 'Readings on record', no_results: 'Done; readings not on record', not_recorded: 'Not in the record' }

const MONTHS = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec']

/** 2026-09-12 → "12 Sep 2026"; without the year, "12 Sep". */
export function longDate(iso: string | null | undefined, withYear = true) {
  if (!iso) return '—'
  const [y, m, d] = iso.slice(0, 10).split('-').map(Number)
  if (!y || !m || !d) return iso
  return withYear ? `${d} ${MONTHS[m - 1]} ${y}` : `${d} ${MONTHS[m - 1]}`
}

/** "on 24 Sep", "29 Sep – 3 Oct". */
export function period(from: string, to: string) {
  return from === to ? longDate(from, false) : `${longDate(from, false)} – ${longDate(to, false)}`
}

function siteParts(at: string) {
  const d = new Date(at)
  if (Number.isNaN(d.getTime())) return null
  const parts = new Intl.DateTimeFormat('en-CA', {
    timeZone: 'Asia/Kolkata', year: 'numeric', month: '2-digit', day: '2-digit', hour: '2-digit', minute: '2-digit', hourCycle: 'h23',
  }).formatToParts(d)
  const get = (t: string) => parts.find(p => p.type === t)?.value ?? ''
  return { date: `${get('year')}-${get('month')}-${get('day')}`, time: `${get('hour')}:${get('minute')}` }
}

/** An instant as the site clock read it: "19 Aug 2026, 10:49". */
export function siteTime(at: string | null | undefined) {
  if (!at) return '—'
  const p = siteParts(at)
  return p ? `${longDate(p.date)}, ${p.time}` : at
}

/** The site's date for an instant, YYYY-MM-DD: 00:30 IST is that day, not the UTC day before. */
export const siteDay = (at: string) => siteParts(at)?.date ?? at.slice(0, 10)

export const count = (n: number | null | undefined) => (n == null ? '—' : n.toLocaleString('en-IN'))
export const metres = (n: number | null | undefined, decimals = 1) =>
  n == null ? '—' : `${n.toLocaleString('en-IN', { minimumFractionDigits: decimals, maximumFractionDigits: decimals })} m`
export const pct = (x: number | null | undefined) => (x == null ? '—' : `${Math.round(x * 100)}%`)
export const plural = (n: number, one: string, many = `${one}s`) => `${n.toLocaleString('en-IN')} ${n === 1 ? one : many}`

// ── Reading the signed sheets ──────────────────────────────────────────────

type Field = keyof MeasurementRow
/** The order assumed when the pasted rows have no heading row. */
export const SHEET_ORDER: Field[] = ['label', 'installedOn', 'shift', 'depthEglM', 'lengthM', 'stoneBuckets', 'stoneM3', 'sheetRef']
export const SHEET_TEMPLATE = 'Column,Date,Shift,Depth from EGL (m),Length from COL (m),Buckets,Stone (m3),Sheet ref'

/** Which field a heading names. Order matters: "Column depth from COL" is a length, not a column number. */
function fieldFor(heading: string): Field | 'skip' | null {
  const h = heading.toLowerCase().replace(/\s+/g, ' ').trim()
  if (!h) return null
  if (/^(sl\.?|s\.?\s?no\.?|sr\.?\s?no\.?|serial)/.test(h) || h.startsWith('remark')) return 'skip'
  if (h.includes('egl') || h.includes('ground level')) return 'depthEglM'
  if (/\bcol\b|cut.?off|length/.test(h) && !/col(umn)?\s*(no|number|id)/.test(h)) return 'lengthM'
  if (h.includes('bucket')) return 'stoneBuckets'
  if (/cum|m3|m³|stone qty|quantity|volume/.test(h)) return 'stoneM3'
  if (h.includes('date')) return 'installedOn'
  if (h.includes('shift')) return 'shift'
  if (/sheet|report|dpr|ref/.test(h)) return 'sheetRef'
  if (/column|probe|^col|label|^no\.?$/.test(h)) return 'label'
  return null
}

/** One line of CSV or tab-separated text, quotes respected. */
function cells(line: string, sep: string): string[] {
  if (sep === '\t') return line.split('\t').map(c => c.trim())
  const out: string[] = []
  let cur = ''
  let quoted = false
  for (let i = 0; i < line.length; i++) {
    const ch = line[i]
    if (quoted) {
      if (ch === '"' && line[i + 1] === '"') { cur += '"'; i++ }
      else if (ch === '"') quoted = false
      else cur += ch
    } else if (ch === '"') quoted = true
    else if (ch === sep) { out.push(cur.trim()); cur = '' }
    else cur += ch
  }
  out.push(cur.trim())
  return out
}

const MON: Record<string, number> = { jan: 1, feb: 2, mar: 3, apr: 4, may: 5, jun: 6, jul: 7, aug: 8, sep: 9, sept: 9, oct: 10, nov: 11, dec: 12 }

/** The dates the sheets are written in (10-Jul-2026, 10/07/2026, 2026-07-10) as YYYY-MM-DD; anything else is left for the server to refuse. */
export function sheetDate(raw: string): string {
  const s = raw.trim()
  let m = s.match(/^(\d{4})-(\d{1,2})-(\d{1,2})$/)
  if (m) return `${m[1]}-${m[2].padStart(2, '0')}-${m[3].padStart(2, '0')}`
  m = s.match(/^(\d{1,2})[-/. ](\d{1,2})[-/. ](\d{2}|\d{4})$/)
  if (m) return `${m[3].length === 2 ? '20' + m[3] : m[3]}-${m[2].padStart(2, '0')}-${m[1].padStart(2, '0')}`
  m = s.match(/^(\d{1,2})[-/ ]([A-Za-z]{3,4})[a-z]*[-/ ,]+(\d{2}|\d{4})$/)
  if (m && MON[m[2].toLowerCase()]) return `${m[3].length === 2 ? '20' + m[3] : m[3]}-${String(MON[m[2].toLowerCase()]).padStart(2, '0')}-${m[1].padStart(2, '0')}`
  return s
}

const NUMERIC: Field[] = ['depthEglM', 'lengthM', 'stoneBuckets', 'stoneM3']
const NAMES: Partial<Record<Field, string>> = { depthEglM: 'depth from EGL', lengthM: 'length', stoneBuckets: 'buckets', stoneM3: 'stone' }

export interface ParsedSheet { rows: MeasurementRow[]; lines: number[]; problems: string[]; headed: boolean }

/**
 * Rows pasted from Excel (tab-separated) or a CSV file. A heading row is used
 * when there is one; otherwise the columns are read in SHEET_ORDER. Lines
 * without a column number (totals, signatures) are passed over.
 */
export function parseSheet(text: string): ParsedSheet {
  const lines = text.replace(/\r\n?/g, '\n').split('\n')
  const sep = lines.some(l => l.includes('\t')) ? '\t' : lines.some(l => l.includes(';')) && !lines.some(l => l.includes(',')) ? ';' : ','
  const rows: MeasurementRow[] = []
  const lineNos: number[] = []
  const problems: string[] = []
  let map: (Field | 'skip' | null)[] | null = null
  let headings: string[] = []
  let headed = false

  lines.forEach((line, i) => {
    if (!line.trim()) return
    const c = cells(line, sep)
    if (!map) {
      const guess = c.map(fieldFor)
      if (guess.includes('label') && guess.filter(g => g && g !== 'skip').length >= 2) { map = guess; headings = c; headed = true; return }
      map = SHEET_ORDER
    }
    // The sheet's foot ("Nos", "Today Total", "Lin m") and any line whose serial number isn't one: not a column.
    if (c.some(v => /total|^nos$|^lin\.? ?m$/i.test(v.trim()))) return
    if (map.some((f, k) => f === 'skip' && /^(sl|s\.?\s?no|sr)/i.test(headings[k] ?? '') && (c[k] ?? '').trim() !== '' && !/^\d+$/.test((c[k] ?? '').trim()))) return
    const row: MeasurementRow = { label: '' }
    let bad = false
    map.forEach((field, k) => {
      if (!field || field === 'skip') return
      const v = (c[k] ?? '').trim()
      if (!v) return
      if (NUMERIC.includes(field)) {
        const x = Number(v.replace(/,/g, ''))
        if (Number.isFinite(x)) (row as unknown as Record<string, number>)[field] = x
        else { problems.push(`Line ${i + 1}: "${v}" is not a number for ${NAMES[field]}.`); bad = true }
      } else if (field === 'installedOn') row.installedOn = sheetDate(v)
      else (row as unknown as Record<string, string>)[field] = v
    })
    if (!row.label) {
      if (Object.keys(row).length > 1) problems.push(`Line ${i + 1}: figures but no column number.`)
      return
    }
    // A "Nos" or "Today Total" line from the sheet's foot is not a column.
    if (!/^\d+$|^T\d+$/i.test(row.label.replace(/\s/g, ''))) return
    if (!bad) { rows.push(row); lineNos.push(i + 1) }
  })
  return { rows, lines: lineNos, problems, headed }
}

// ── The report's opening findings ──────────────────────────────────────────

export interface Finding { tone: 'good' | 'warn' | 'bad' | 'info'; text: string }

/** What a reader should take from the register, most important first, each one traceable to a section below. */
export function findings(s: import('@/api/vsc.api').VscSummary, events: import('@/api/vsc.api').VscEvent[] = []): Finding[] {
  const out: Finding[] = []
  const lastDate = s.dates.completedOn ?? s.dates.lastReport
  if (s.done.complete) {
    out.push({ tone: 'good', text: `All ${count(s.scope.columns)} columns are done (${longDate(s.dates.startedOn)} to ${longDate(lastDate)}): ${count(s.done.reportedColumns)} reported day by day, ${count(s.done.unreportedColumns)} on days with no report.` })
  } else {
    out.push({ tone: 'info', text: `${count(s.done.columns)} of ${count(s.scope.columns)} columns done (${s.done.percent}%).` })
  }
  if (s.unreported.length) {
    out.push({ tone: 'warn', text: `No daily report covers ${plural(s.done.unreportedColumns, 'column')}: ${s.unreported.map(p => (p.kind === 'after' ? `${p.columns} after the last report (${period(p.from, p.to)})` : `${p.columns} on ${period(p.from, p.to)}`)).join('; ')}. Their dates come only from Keller's signed sheets.` })
  }
  if (s.columns.measured < s.columns.total) {
    out.push({
      tone: 'warn',
      text: s.columns.measured === 0
        ? `Every length here is the nominal ${metres(s.done.nominalMetres)} (columns × 6.1 m). None has been entered from the signed sheets, so nothing here is fit to bill on yet.`
        : `${count(s.columns.measured)} of ${count(s.columns.total)} columns are measured (${metres(s.columns.measuredMetres, 2)}); the rest are at the nominal 6.1 m.`,
    })
  }
  const by = (p: string) => s.parties.find(x => x.party === p)
  const kipl = by('kipl'), keller = by('keller'), disputed = by('disputed')
  if (kipl) {
    const stone = s.causes.find(c => c.cause === 'stone_supply')
    out.push({ tone: 'bad', text: `${plural(kipl.days, 'low day')} ${kipl.days === 1 ? 'is' : 'are'} put down to KIPL, about ${count(kipl.shortfall)} columns short${stone ? `; stone supply on ${stone.dates.map(d => longDate(d, false)).join(', ')}` : ''}. Expect Keller to claim idle time for these.` })
  }
  if (keller) out.push({ tone: 'info', text: `${plural(keller.days, 'low day')} ${keller.days === 1 ? 'is' : 'are'} put down to Keller (plant breakdowns and set-up), about ${count(keller.shortfall)} columns short: KIPL's answer to any idle-time claim.` })
  if (disputed) out.push({ tone: 'warn', text: `${plural(disputed.days, 'day')} ${disputed.days === 1 ? 'is' : 'are'} disputed in writing between KIPL and Keller.` })
  const testsMissing = (s.tests.group.scope - s.tests.group.withResults) + (s.tests.single.scope - s.tests.single.withResults)
  if (testsMissing > 0) {
    out.push({ tone: 'bad', text: `${plural(testsMissing, 'load test')} of ${s.tests.group.scope + s.tests.single.scope} ${testsMissing === 1 ? 'has' : 'have'} no readings on record${s.tests.unsigned.length ? `, and the ${s.tests.unsigned.join(', ')} sheet is not signed by KIPL or UEED` : ''}.` })
  }
  const open = events.filter(e => e.status === 'open')
  if (open.length) out.push({ tone: 'warn', text: `Still open: ${open.map(e => `${e.title} (${longDate(siteDay(e.occurredAt), false)})`).join('; ')}.` })
  return out
}
