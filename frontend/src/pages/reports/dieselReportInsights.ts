/**
 * The words in the monthly diesel report: formats, and the handful of
 * findings that open it. Kept apart from the page so what it says can be
 * tested against the figures it says it about.
 */
import type { FuelWarning, MonthlyReport, ReportMachine } from '@/api/fuel.api'

const MONTHS = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December']

/** 'YYYY-MM' → 'November 2026'. */
export const monthName = (m: string) => `${MONTHS[Number(m.slice(5, 7)) - 1]} ${m.slice(0, 4)}`
/** 'YYYY-MM' → 'Nov'. */
export const monthShort = (m: string) => MONTHS[Number(m.slice(5, 7)) - 1].slice(0, 3)
/** 'YYYY-MM-DD' → '9 Dec'. */
export const dayMonth = (d: string) => `${Number(d.slice(8, 10))} ${monthShort(d.slice(0, 7))}`

/** A zero that came from negating nothing prints as 0, not -0. */
const clean = (v: number) => (Object.is(v, -0) ? 0 : v)

/** Indian grouping: ₹2,47,852. Whole rupees unless asked. */
export const rupees = (v: number | null | undefined, decimals = 0) =>
  v == null ? '—' : `₹${clean(v).toLocaleString('en-IN', { minimumFractionDigits: decimals, maximumFractionDigits: decimals })}`

/** A rate: ₹95.33/L. */
export const perLitre = (v: number | null | undefined) => (v == null ? '—' : `${rupees(v, 2)}/L`)

export const litres = (v: number | null | undefined) =>
  v == null ? '—' : `${clean(v).toLocaleString('en-IN', { maximumFractionDigits: 1 })} L`

/** Change from `before` to `now` as a fraction, or null when there is no before. */
export function change(now: number, before: number): number | null {
  return before > 0 ? (now - before) / before : null
}

/** 0.2 → '20%'. */
export const pct = (f: number) => `${Math.round(Math.abs(f) * 100)}%`

/** 'x% more than', 'x% less than', or 'the same as' when it rounds to nothing. */
const against = (c: number) => (Math.round(Math.abs(c) * 100) === 0 ? 'the same as' : `${pct(c)} ${c >= 0 ? 'more' : 'less'} than`)

export const efficiency = (m: Pick<ReportMachine, 'rate' | 'unit'>) =>
  m.rate == null ? '—' : `${m.rate.toFixed(m.unit === 'km/L' ? 2 : 1)} ${m.unit}`

/**
 * What this month's totals are set against: 'October', or for a month in
 * progress the same days of last month, '1–9 November'.
 */
export function comparedWith(r: Pick<MonthlyReport, 'inProgress' | 'previousMonth' | 'previousTo'>): string {
  const name = monthName(r.previousMonth).split(' ')[0]
  return r.inProgress ? `1–${Number(r.previousTo.slice(8, 10))} ${name}` : name
}

export type Tone = 'good' | 'bad' | 'warn' | 'info'
export interface Finding { tone: Tone; text: string }

/**
 * What stands out this month, most important first: money owed or at risk,
 * machines burning worse, spend and rates against last month, gaps in the
 * data behind it all.
 */
export function findings(r: MonthlyReport): Finding[] {
  const out: Finding[] = []
  const fuel = r.fuel ?? 'diesel'
  const t = r.summary.totals[fuel]
  const prev = r.previous
  // Machines' rates (L/hr, km/L) compare with the whole of last month; totals
  // with the same span of it.
  const last = monthName(r.previousMonth).split(' ')[0]
  const span = comparedWith(r)

  if (r.pump && r.pump.closing < 0) {
    out.push({ tone: 'bad', text: `The ${r.pump.supplier} account is overdrawn by ${rupees(-r.pump.closing)}: the pump is giving credit.` })
  } else if (r.pump && r.pump.daysCovered != null && r.pump.daysCovered < 7) {
    out.push({ tone: 'warn', text: `The advance with ${r.pump.supplier} covers about ${r.pump.daysCovered} days of ${fuel}. Time for a payment.` })
  }

  const worse = r.machines.filter(m => m.flag === 'worse_than_usual').sort((a, b) => (b.worseBy ?? 0) - (a.worseBy ?? 0))
  for (const m of worse.slice(0, 3)) {
    out.push({
      tone: 'bad',
      text: m.unit === 'km/L'
        ? `${m.name} gave ${efficiency(m)}, ${pct(m.worseBy!)} worse than ${last}'s ${m.previousRate!.toFixed(2)} km/L.`
        : `${m.name} burnt ${efficiency(m)}, ${pct(m.worseBy!)} more than ${last}'s ${m.previousRate!.toFixed(1)} L/hr.`,
    })
  }
  if (worse.length > 3) out.push({ tone: 'bad', text: `${worse.length - 3} more machines burnt worse than in ${last}; see the machine table.` })

  const firms = r.recoverable.firms.filter(f => f.litres > 0)
  if (firms.length) {
    // An unpriced cost is unknown, not nothing: no total that would understate it.
    const value = firms.some(f => f.cost == null) ? null : firms.reduce((s, f) => s + (f.cost ?? 0), 0)
    const names = firms.map(f => f.ownerName).join(', ')
    const worth = value == null ? 'value not known until every purchase has a price' : rupees(value)
    out.push({ tone: 'warn', text: `${litres(firms.reduce((s, f) => s + f.litres, 0))} (${worth}) went into hired machines from ${names}. Deduct it from their bills.` })
  }

  if (t.receivedAmount > 0 || prev.receivedAmount > 0) {
    const c = change(t.receivedAmount, prev.receivedAmount)
    out.push({
      tone: c != null && c > 0.2 ? 'warn' : 'info',
      text: c == null
        ? `${rupees(t.receivedAmount)} spent on ${litres(t.received)}. Nothing was bought in ${span}.`
        : `${rupees(t.receivedAmount)} spent on ${litres(t.received)}, ${against(c)} ${span}'s ${rupees(prev.receivedAmount)}.`,
    })
  }

  if (r.rates) {
    const p = prev.averageRate
    const range = r.rates.min !== r.rates.max ? `, between ${perLitre(r.rates.min)} and ${perLitre(r.rates.max)}` : ''
    if (p == null) {
      out.push({ tone: 'info', text: `Paid ${perLitre(r.rates.average)} on average${range}.` })
    } else {
      const d = r.rates.average - p
      out.push({
        tone: d > 0.005 ? 'warn' : d < -0.005 ? 'good' : 'info',
        text: Math.abs(d) < 0.005
          ? `Paid ${perLitre(r.rates.average)} on average${range}, the same as ${span}.`
          : `Paid ${perLitre(r.rates.average)} on average${range}, ${rupees(Math.abs(d), 2)} ${d > 0 ? 'more' : 'less'} a litre than ${span}.`,
      })
    }
  }

  if (t.issued > 0) {
    const c = change(t.issued, prev.issued)
    out.push({
      tone: 'info',
      text: `${litres(t.issued)} issued, worth ${rupees(t.issuedCost)} at average cost${c == null ? '' : `, ${against(c)} ${span}`}.`,
    })
  }

  const gaps = r.summary.warnings.length
  if (gaps) {
    out.push({
      tone: 'warn',
      text: gaps === 1
        ? 'One gap in the register affects these figures; it is listed at the end.'
        : `${gaps} gaps in the register affect these figures; they are listed at the end.`,
    })
  }

  if (!out.length) out.push({ tone: 'info', text: `Nothing was bought or issued in ${monthName(r.month)}.` })
  return out
}

/** A register warning, in a sentence. */
export function gapText(w: FuelWarning): string {
  switch (w.kind) {
    case 'negative_stock':
      return `Stock went below zero on ${dayMonth(w.date)} (${litres(w.balance)}): an issue was recorded before the purchase that supplied it.`
    case 'meter_backwards':
      return `${w.name}'s meter went backwards on ${dayMonth(w.date)}, from ${w.previous} to ${w.reading}: one reading is wrong.`
    case 'no_meter':
      return `No meter reading at any fill for ${w.machines.map(m => m.name).join(', ')}, so their burn cannot be checked.`
    case 'unlisted_machine':
      return `${litres(w.litres)} issued to "${w.logbookMachine}", which is not on the machine list.`
    case 'unpriced_receipts':
      return w.count === 1
        ? `One purchase (${litres(w.litres)}) carries no rate or amount, so issues after it are not fully valued.`
        : `${w.count} purchases (${litres(w.litres)}) carry no rate or amount, so issues after them are not fully valued.`
  }
}

const ROLE_LABELS: Record<string, string> = {
  super_admin: 'Super Admin',
  admin: 'Administrator',
  project_manager: 'Project Manager',
  engineer: 'Site Engineer',
  accounts: 'Accounts',
  qa_engineer: 'QA Engineer',
  supervisor: 'Supervisor',
  hr_officer: 'HR Officer',
  liaison_officer: 'Liaison Officer',
  accountant: 'Accountant',
  field_staff: 'Field Staff',
  viewer: 'Viewer',
}

export interface DieselSignOff {
  preparedByName: string | null
  preparedByTitle: string | null
  projectManagerName: string | null
  projectManagerTitle: string
}

/** Resolves bottom-of-report signatory names: user edits > backend report > auth/project context. */
export function resolveDieselSignOff(
  r: Pick<MonthlyReport, 'signOff'>,
  user?: { name?: string | null; role?: string | null; designation?: string | null } | null,
  project?: { manager?: { name?: string | null; designation?: string | null } | null } | null,
  overrides?: { preparedBy?: string; projectManager?: string },
): DieselSignOff {
  const cleanText = (v: string | null | undefined) => (v?.trim() ? v.trim() : null)
  const roleTitle = user?.role ? ROLE_LABELS[user.role] ?? null : null
  return {
    preparedByName: cleanText(overrides?.preparedBy) ?? cleanText(r.signOff?.preparedBy?.name) ?? cleanText(user?.name),
    preparedByTitle: cleanText(r.signOff?.preparedBy?.title) ?? cleanText(user?.designation) ?? roleTitle,
    projectManagerName: cleanText(overrides?.projectManager) ?? cleanText(r.signOff?.projectManager?.name) ?? cleanText(project?.manager?.name),
    projectManagerTitle: cleanText(r.signOff?.projectManager?.title) ?? cleanText(project?.manager?.designation) ?? 'Project Manager',
  }
}
