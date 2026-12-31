/**
 * The words of the monthly fuel report, for the PDF the app downloads.
 *
 * The same sentences the website's report page prints
 * (frontend/src/pages/reports/dieselReportInsights.ts), so a report read on
 * the phone and one printed from the website say the same thing. Change the
 * two together.
 *
 * One difference: the PDF's built-in fonts have no rupee sign, so amounts are
 * written "Rs 2,47,852", the way a typed bill writes them.
 */
import type { FuelWarning } from './fuel-math'
import type { MachineCost, MonthlyReport } from './fuel-report'
import type { PumpLine } from './pump-math'

const MONTHS = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December']

/** "2026-12" → "December 2026". */
export const monthName = (m: string) => `${MONTHS[Number(m.slice(5, 7)) - 1]} ${m.slice(0, 4)}`
export const monthShort = (m: string) => MONTHS[Number(m.slice(5, 7)) - 1].slice(0, 3)
/** "2026-12-09" → "9 Dec". */
export const dayMonth = (d: string) => `${Number(d.slice(8, 10))} ${monthShort(d.slice(0, 7))}`

/** A zero that came from negating nothing prints as 0, not -0. */
const clean = (v: number) => (Object.is(v, -0) ? 0 : v)

/** Indian grouping: Rs 2,47,852. Whole rupees unless asked. */
export const rupees = (v: number | null | undefined, decimals = 0) =>
  v == null ? '—' : `Rs ${clean(v).toLocaleString('en-IN', { minimumFractionDigits: decimals, maximumFractionDigits: decimals })}`

/** A rate: Rs 95.33/L. */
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

export const efficiency = (m: Pick<MachineCost, 'rate' | 'unit'>) =>
  m.rate == null ? '—' : `${m.rate.toFixed(m.unit === 'km/L' ? 2 : 1)} ${m.unit}`

/**
 * What this month's totals are set against: 'October', or for a month in
 * progress the same days of last month, '1–9 November'.
 */
export function comparedWith(r: Pick<MonthlyReport, 'inProgress' | 'previousMonth' | 'previousTo'>): string {
  const name = monthName(r.previousMonth).split(' ')[0]
  return r.inProgress ? `1–${Number(r.previousTo.slice(8, 10))} ${name}` : name
}

/** "1–31 December 2026", or "1–16 December 2026 (month to date)". */
export function spanText(r: Pick<MonthlyReport, 'from' | 'to' | 'month' | 'inProgress'>): string {
  return `${Number(r.from.slice(8, 10))}–${Number(r.to.slice(8, 10))} ${monthName(r.month)}${r.inProgress ? ' (month to date)' : ''}`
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

/** A pump statement line's particulars: "NEFT · ref 4471", "Purchase, bill 2231 · 500 L @ Rs 89.62/L". */
export function pumpParticulars(l: Pick<PumpLine, 'kind' | 'mode' | 'reference' | 'litres' | 'rate' | 'estimated'>): string {
  if (l.kind === 'payment') return [l.mode ?? 'Payment', l.reference ? `ref ${l.reference}` : null].filter(Boolean).join(' · ')
  const what = l.kind === 'lift' ? 'Lifted outside the register' : `Purchase${l.reference ? `, bill ${l.reference}` : ''}`
  const detail = l.litres != null ? `${litres(l.litres)}${l.rate != null ? ` @ ${perLitre(l.rate)}` : ''}${l.estimated ? ' (at list rate)' : ''}` : null
  return [what, detail].filter(Boolean).join(' · ')
}

/** KIPL-diesel-report-2026-12.pdf */
export const reportFileName = (fuel: string, month: string) => `KIPL-${fuel}-report-${month}.pdf`
