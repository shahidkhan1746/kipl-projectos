/**
 * The diesel (or petrol) register's month, as a report: what came in and what it cost,
 * where it went and what each machine did with it, what is owed back, and
 * where the pump account stands.
 *
 * Built from the same ledger and summary the register shows (fuel-math.ts,
 * pump-math.ts), so the report and the register cannot disagree.
 */
import { runLedger, summarise, type FuelKind, type FuelSummary, type LedgerInput, type LedgerRow, type MachineInput, type MachineUse } from './fuel-math'
import type { PumpAccount, PumpLine } from './pump-math'

/** A machine burning this much worse than last month is called out. */
export const WORSE_THAN_USUAL = 0.15

/** Months of history the trend shows, this one included. */
export const TREND_MONTHS = 6

export interface ReportEntry extends LedgerInput {
  billNo?: string | null
  supplier?: string | null
  supplierId?: string | null
  remarks?: string | null
}

export interface MachineCost {
  machineId: string
  name: string
  ownership: MachineUse['ownership']
  ownerName: string | null
  meterUnit: 'hours' | 'km'
  litres: number
  cost: number | null
  /** This machine's share of the month's issued value, 0 to 1. */
  share: number | null
  /** L/hr for plant, km/L for vehicles on an odometer. Null when the readings cannot give one. */
  rate: number | null
  unit: 'L/hr' | 'km/L'
  previousRate: number | null
  /**
   * How much worse than last month, as a fraction: positive is worse. For
   * L/hr more is worse; for km/L less is.
   */
  worseBy: number | null
  /** Rupees per hour worked, or per km driven. */
  costPerUnit: number | null
  /** Hours or km the logbook records for it this month. */
  use: number | null
  flag: 'worse_than_usual' | null
}

export interface MonthTotals {
  month: string
  received: number
  receivedAmount: number
  issued: number
  issuedCost: number
  /** Rupees per litre paid this month: amount over the priced litres bought. */
  averageRate: number | null
}

export interface Purchase {
  id: string
  date: string
  litres: number
  rate: number | null
  amount: number | null
  billNo: string | null
  supplier: string | null
}

export interface PumpMonth {
  supplier: string
  /** The advance at the start of the month. Negative means the pump was giving credit. */
  opening: number
  paid: number
  payments: number
  /** Register purchases and lifts paid from the advance. */
  taken: number
  litresTaken: number
  closing: number
  lines: PumpLine[]
  /** As of today, for the month in progress only. */
  daysCovered: number | null
  balanceLitres: number | null
}

export interface MonthlyReport {
  month: string
  /** Which register this is: diesel or petrol. Every figure is of that fuel. */
  fuel: FuelKind
  from: string
  /** The month's last day, or today for the month in progress. */
  to: string
  previousMonth: string
  inProgress: boolean
  generatedOn: string
  summary: FuelSummary
  /**
   * Last month, to compare with. For a month in progress, only the same days
   * of last month (1 to today's date), so nine days are not set against thirty.
   */
  previous: MonthTotals
  /** The last day `previous` covers. */
  previousTo: string
  trend: MonthTotals[]
  daily: { date: string; received: number; issued: number; balance: number }[]
  purchases: Purchase[]
  rates: { average: number; min: number; max: number; first: number; last: number } | null
  machines: MachineCost[]
  /**
   * Diesel out of our stock but not into our machines. firmsTotal is money to
   * deduct from hire bills; staffTotal is allowances, accounted for but not
   * recovered. Null when any of it could not be valued.
   */
  recoverable: { firms: FuelSummary['hiredOwners']; staff: FuelSummary['staff']; firmsTotal: number | null; staffTotal: number | null }
  pump: PumpMonth | null
}

const round = (v: number, places = 2) => Math.round(v * 10 ** places) / 10 ** places
const pad = (n: number) => String(n).padStart(2, '0')

/** 'YYYY-MM' moved by `by` months. */
export function shiftMonth(month: string, by: number): string {
  const y = Number(month.slice(0, 4)), m = Number(month.slice(5, 7)) - 1 + by
  const d = new Date(Date.UTC(y, m, 1))
  return `${d.getUTCFullYear()}-${pad(d.getUTCMonth() + 1)}`
}

export function monthBounds(month: string): { from: string; to: string } {
  const y = Number(month.slice(0, 4)), m = Number(month.slice(5, 7))
  const last = new Date(Date.UTC(y, m, 0)).getUTCDate()
  return { from: `${month}-01`, to: `${month}-${pad(last)}` }
}

function totalsFor(month: string, rows: LedgerRow<ReportEntry>[], machines: MachineInput[], today: string, upTo?: string, fuel: FuelKind = 'diesel'): MonthTotals {
  const bounds = monthBounds(month)
  const from = bounds.from
  const to = upTo && upTo < bounds.to ? upTo : bounds.to
  const t = summarise(rows, machines, from, to, new Map(), today).totals[fuel]
  const pricedLitres = rows
    .filter(r => r.entry.fuelType === fuel && r.entry.entryType === 'receipt' && r.entry.date >= from && r.entry.date <= to)
    .filter(r => r.entry.amount != null || r.entry.rate != null)
    .reduce((s, r) => s + r.change, 0)
  return {
    month,
    received: t.received,
    receivedAmount: t.receivedAmount,
    issued: t.issued,
    issuedCost: t.issuedCost,
    averageRate: pricedLitres > 0 ? round(t.receivedAmount / pricedLitres) : null,
  }
}

/** L/hr for plant, km/L for vehicles, from the meter or else the logbook. */
function rateOf(u: MachineUse | undefined): number | null {
  if (!u) return null
  return u.meterUnit === 'km' ? (u.kmPerLitre ?? u.logbookKmPerLitre) : (u.meterRate ?? u.logbookRate)
}

export interface ReportInput {
  month: string
  today: string
  entries: ReportEntry[]
  machines: MachineInput[]
  /** Logbook hours or km per machine, for this month and the one before. */
  logbookUse: Map<string, number>
  previousLogbookUse: Map<string, number>
  /** The default supplier's account over its whole history. */
  pump: PumpAccount | null
  /** Diesel (the default) or petrol. */
  fuel?: FuelKind
  supplierNames?: Map<string, string>
}

export function monthlyReport(input: ReportInput): MonthlyReport {
  const { month, today, machines } = input
  const fuel: FuelKind = input.fuel ?? 'diesel'
  const bounds = monthBounds(month)
  const inProgress = today >= bounds.from && today <= bounds.to
  const to = inProgress ? today : bounds.to
  const from = bounds.from
  const previousMonth = shiftMonth(month, -1)
  const prevBounds = monthBounds(previousMonth)

  const rows = runLedger(input.entries, machines)
  const summary = summarise(rows, machines, from, to, input.logbookUse, today)
  const previousSummary = summarise(rows, machines, prevBounds.from, prevBounds.to, input.previousLogbookUse, today)

  const trend = Array.from({ length: TREND_MONTHS }, (_, i) => totalsFor(shiftMonth(month, i - TREND_MONTHS + 1), rows, machines, today, undefined, fuel))

  // Day by day, this fuel: what came in, what went out, and the stock that night.
  const diesel = rows.filter(r => r.entry.fuelType === fuel)
  // One pass to group the month's rows by day, not a scan of the whole
  // ledger for each day of it.
  const byDay = new Map<string, LedgerRow<ReportEntry>[]>()
  for (const r of diesel) {
    if (r.entry.date < from || r.entry.date > to) continue
    const list = byDay.get(r.entry.date) ?? []
    list.push(r)
    byDay.set(r.entry.date, list)
  }
  const daily: MonthlyReport['daily'] = []
  let balance = summary.stock[fuel].opening
  for (let d = from; d <= to; d = nextDay(d)) {
    const today_ = byDay.get(d) ?? []
    const received = round(today_.filter(r => r.entry.entryType === 'receipt').reduce((s, r) => s + r.change, 0))
    // Subtracted from 0, not negated: a day with no issues reads 0, not -0.
    const issued = round(today_.filter(r => r.entry.entryType === 'issue').reduce((s, r) => s - r.change, 0))
    if (today_.length) balance = today_[today_.length - 1].balance
    daily.push({ date: d, received, issued, balance: round(balance) })
  }

  const purchases: Purchase[] = diesel
    .filter(r => r.entry.entryType === 'receipt' && r.entry.date >= from && r.entry.date <= to)
    .map(r => {
      const litres = Number(r.entry.litres)
      const amount = r.entry.amount != null ? Number(r.entry.amount) : r.entry.rate != null ? round(Number(r.entry.rate) * litres) : null
      const rate = r.entry.rate != null ? Number(r.entry.rate) : amount !== null && litres > 0 ? round(amount / litres) : null
      // The name written on the purchase, as billed; the supplier's current
      // name only when none was kept.
      const supplier = r.entry.supplier?.trim() || (r.entry.supplierId && input.supplierNames?.get(r.entry.supplierId)) || null
      return { id: r.entry.id, date: r.entry.date, litres, rate, amount, billNo: r.entry.billNo ?? null, supplier }
    })

  const priced = purchases.filter(p => p.rate !== null && p.amount !== null)
  const pricedLitres = priced.reduce((s, p) => s + p.litres, 0)
  const rates = priced.length && pricedLitres > 0
    ? {
        average: round(priced.reduce((s, p) => s + (p.amount ?? 0), 0) / pricedLitres),
        min: Math.min(...priced.map(p => p.rate!)),
        max: Math.max(...priced.map(p => p.rate!)),
        first: priced[0].rate!,
        last: priced[priced.length - 1].rate!,
      }
    : null

  // One fuel's report: the other fuel's machines, their costs and any of it
  // given to hire firms or staff stay out of every figure below.
  const dieselUse = summary.machines.filter(u => u.fuelType === fuel)
  const issuedValue = summary.totals[fuel].issuedCost
  const prevById = new Map(previousSummary.machines.map(u => [u.machineId, u]))
  const machineCosts: MachineCost[] = dieselUse
    .filter(u => u.litres > 0 && u.ownership !== 'staff')
    .map(u => {
      const rate = rateOf(u)
      const previousRate = rateOf(prevById.get(u.machineId))
      // L/hr: more is worse. km/L: less is.
      const worse = rate !== null && previousRate !== null && previousRate > 0
        ? (u.meterUnit === 'km' ? (previousRate - rate) / previousRate : (rate - previousRate) / previousRate)
        : null
      const perLitre = u.cost !== null && u.litres > 0 ? u.cost / u.litres : null
      const costPerUnit = perLitre === null || rate === null || rate <= 0
        ? null
        : round(u.meterUnit === 'km' ? perLitre / rate : perLitre * rate)
      return {
        machineId: u.machineId,
        name: u.name,
        ownership: u.ownership,
        ownerName: u.ownerName,
        meterUnit: u.meterUnit,
        litres: u.litres,
        cost: u.cost,
        share: u.cost !== null && issuedValue > 0 ? round(u.cost / issuedValue, 4) : null,
        rate,
        unit: u.meterUnit === 'km' ? 'km/L' as const : 'L/hr' as const,
        previousRate,
        worseBy: worse === null ? null : round(worse, 3),
        costPerUnit,
        use: u.logbookUse,
        // 15% or more, judged before rounding: exactly 15% is flagged.
        flag: worse !== null && worse >= WORSE_THAN_USUAL - 1e-9 ? 'worse_than_usual' as const : null,
      }
    })
    .sort((a, b) => (b.cost ?? -1) - (a.cost ?? -1) || b.litres - a.litres)

  const sum = (costs: (number | null)[]) => (costs.some(c => c === null) ? null : round(costs.reduce<number>((s, c) => s + (c ?? 0), 0)))
  // Grouped as the register's summary does, from diesel alone.
  const firmMap = new Map<string, FuelSummary['hiredOwners'][number]>()
  const staffMap = new Map<string, FuelSummary['staff'][number]>()
  for (const u of dieselUse) {
    if (!u.litres) continue
    if (u.ownership === 'hired') {
      const key = u.ownerName?.trim() || 'Hire firm not named'
      const o = firmMap.get(key) ?? { ownerName: key, fuelType: fuel, litres: 0, cost: 0, machines: [] }
      o.litres = round(o.litres + u.litres)
      o.cost = o.cost === null || u.cost === null ? null : round(o.cost + u.cost)
      o.machines.push(u.name)
      firmMap.set(key, o)
    } else if (u.ownership === 'staff') {
      const key = u.ownerName?.trim() || u.operator?.trim() || 'Staff member not named'
      const p = staffMap.get(key) ?? { person: key, fuelType: fuel, litres: 0, fills: 0, cost: 0, vehicles: [] }
      p.litres = round(p.litres + u.litres)
      p.fills += u.fills
      p.cost = p.cost === null || u.cost === null ? null : round(p.cost + u.cost)
      p.vehicles.push(u.name)
      staffMap.set(key, p)
    }
  }
  const firms = [...firmMap.values()]
  const staff = [...staffMap.values()]
  const recoverable = {
    firms,
    staff,
    firmsTotal: sum(firms.map(f => f.cost)),
    staffTotal: sum(staff.map(x => x.cost)),
  }

  // The pump statement is money (payments in, purchases out) and is not split
  // by fuel, so it belongs to the diesel report; the petrol report lists its
  // purchases with their supplier instead.
  let pump: PumpMonth | null = null
  if (input.pump && fuel === 'diesel') {
    const all = input.pump.lines
    const before = all.filter(l => l.date < from)
    const lines = all.filter(l => l.date >= from && l.date <= to)
    const opening = before.length ? before[before.length - 1].balance : 0
    const pays = lines.filter(l => l.kind === 'payment')
    const takes = lines.filter(l => l.kind !== 'payment')
    pump = {
      supplier: input.pump.supplier.name,
      opening,
      paid: round(pays.reduce((s, l) => s + l.amount, 0)),
      payments: pays.length,
      taken: round(takes.reduce((s, l) => s + l.amount, 0)),
      litresTaken: round(takes.reduce((s, l) => s + (l.litres ?? 0), 0)),
      closing: lines.length ? lines[lines.length - 1].balance : opening,
      lines,
      daysCovered: inProgress ? input.pump.daysCovered : null,
      balanceLitres: inProgress ? input.pump.balanceLitres : null,
    }
  }

  // The same days of last month while this one is running: day 31 of a
  // 30-day month is its last day.
  const previousTo = inProgress
    ? `${previousMonth}-${pad(Math.min(Number(to.slice(8, 10)), Number(prevBounds.to.slice(8, 10))))}`
    : prevBounds.to
  return {
    month, fuel, from, to, previousMonth, inProgress, generatedOn: today,
    summary,
    previous: totalsFor(previousMonth, rows, machines, today, previousTo, fuel),
    previousTo,
    trend,
    daily,
    purchases,
    rates,
    machines: machineCosts,
    recoverable,
    pump,
  }
}

function nextDay(iso: string): string {
  const d = new Date(`${iso}T00:00:00Z`)
  d.setUTCDate(d.getUTCDate() + 1)
  return d.toISOString().slice(0, 10)
}
