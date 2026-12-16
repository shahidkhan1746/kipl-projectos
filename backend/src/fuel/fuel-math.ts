/**
 * Pure arithmetic for the fuel register: running stock, the value of what was
 * issued, and how much each machine burns. No database, so it can be tested
 * line by line against the paper register it replaces.
 */

export type FuelKind = 'diesel' | 'petrol'
export type EntryKind = 'receipt' | 'issue' | 'adjustment'

export interface LedgerInput {
  id: string
  entryType: EntryKind
  fuelType: FuelKind
  date: string
  litres: number | string
  rate?: number | string | null
  amount?: number | string | null
  machineId?: string | null
  logbookMachine?: string | null
  meterReading?: number | string | null
  createdAt?: Date | string
}

/**
 * owned: the company's. hired: a hire firm's, named in ownerName. staff: a
 * staff member's own vehicle (ownerName is the person), given diesel from the
 * store as an allowance, such as an operator's car for the commute.
 */
export type Ownership = 'owned' | 'hired' | 'staff'

export interface MachineInput {
  id: string
  name: string
  ownership: Ownership
  ownerName?: string | null
  operator?: string | null
  fuelType: FuelKind
  meterUnit: 'hours' | 'km'
  /** An hour meter read in hours and minutes (the DG panel); otherwise decimal hours. */
  meterMinutes?: boolean
  logbookNames?: string | null
  active?: boolean
}

export interface LedgerRow<T extends LedgerInput = LedgerInput> {
  entry: T
  /** Litres this entry moved: + into stock, − out of it. */
  change: number
  /** Stock of this fuel after this entry. */
  balance: number
  /** Average rate paid for this fuel up to this entry, rupees per litre. Null until a priced receipt exists. */
  averageRate: number | null
  /** Issues only: litres at the average rate to date. */
  cost: number | null
  /** The machine, from the entry or matched from the logbook's name for it. */
  machineId: string | null
}

const num = (v: number | string | null | undefined) => (v === null || v === undefined || v === '' ? null : Number(v))
const round = (v: number, places = 2) => Math.round(v * 10 ** places) / 10 ** places

/** Within one day, stock arriving is counted before stock leaving. */
const ORDER: Record<EntryKind, number> = { adjustment: 0, receipt: 1, issue: 2 }

export function sortEntries<T extends LedgerInput>(entries: T[]): T[] {
  const sorted = [...entries].sort((a, b) =>
    a.date.localeCompare(b.date)
    || ORDER[a.entryType] - ORDER[b.entryType]
    || new Date(a.createdAt ?? 0).getTime() - new Date(b.createdAt ?? 0).getTime()
    || a.id.localeCompare(b.id))
  // Two fills of one machine on the same day (the DG set, morning and evening):
  // the meter says which came first, whatever order they were typed in. Typed
  // evening-first, the meter would seem to run backwards and the burn would be
  // measured the wrong way round. Only those fills swap places; nothing else moves.
  const sameDay = new Map<string, number[]>()
  sorted.forEach((e, i) => {
    if (e.entryType !== 'issue' || !e.machineId || num(e.meterReading) === null) return
    const key = `${e.date}|${e.machineId}`
    const at = sameDay.get(key)
    if (at) at.push(i); else sameDay.set(key, [i])
  })
  for (const at of sameDay.values()) {
    if (at.length < 2) continue
    const byMeter = at.map(i => sorted[i]).sort((a, b) => num(a.meterReading)! - num(b.meterReading)!)
    at.forEach((i, k) => { sorted[i] = byMeter[k] })
  }
  return sorted
}

export function signedLitres(e: Pick<LedgerInput, 'entryType' | 'litres'>) {
  const l = Number(e.litres)
  return e.entryType === 'issue' ? -Math.abs(l) : e.entryType === 'receipt' ? Math.abs(l) : l
}

/** "JCB-01", "jcb 01" and "JCB01" are the same machine to a person typing them. */
/**
 * A meter reading as the meter shows it: the DG panel in hours and minutes,
 * "1,094 h 48 min" (stored as 1094.8 hours); other hour meters in decimal
 * hours, "7,644.5 h"; odometers in km.
 */
export function meterText(v: number, unit: 'hours' | 'km', minutes = false) {
  if (unit === 'km') return `${v.toLocaleString('en-IN', { maximumFractionDigits: 2 })} km`
  if (!minutes) return `${v.toLocaleString('en-IN', { maximumFractionDigits: 2 })} h`
  const total = Math.round(v * 60)
  return `${Math.floor(total / 60).toLocaleString('en-IN')} h ${total % 60} min`
}

/** A generator's panel reads hours and minutes: DG set, genset, generator. */
export const GENERATOR = /\b(dg|d\.g|gen-?sets?|generators?)\b/i

/**
 * Whether a machine's readings are typed and shown in hours and minutes. A
 * machine with no setting yet (added by the previous release during a
 * deploy) goes by its name: a DG set does, an excavator does not. Either
 * way the reading itself is decimal hours; this is only how it is written.
 */
export const readsMinutes = (m: { meterUnit: 'hours' | 'km'; meterMinutes?: boolean | null; name: string; kind?: string | null }) =>
  m.meterUnit === 'hours' && (m.meterMinutes ?? GENERATOR.test(`${m.name} ${m.kind ?? ''}`))

export const normaliseName = (s: string | null | undefined) => (s ?? '').toLowerCase().replace(/[^a-z0-9]/g, '')

/** The machine a logbook entry means, from the names each machine goes by. */
export function matchLogbookName<M extends Pick<MachineInput, 'id' | 'name' | 'logbookNames'>>(name: string | null | undefined, machines: M[]): M | null {
  const key = normaliseName(name)
  if (!key) return null
  return machines.find(m => [m.name, ...(m.logbookNames ?? '').split(',')].some(n => normaliseName(n) === key)) ?? null
}

/** Every entry in order, with the stock after it and, for issues, what the fuel cost. */
export function runLedger<T extends LedgerInput>(entries: T[], machines: MachineInput[] = []): LedgerRow<T>[] {
  const stock: Record<string, number> = {}
  const bought: Record<string, { litres: number; amount: number }> = {}
  return sortEntries(entries).map(entry => {
    const fuel = entry.fuelType
    const change = signedLitres(entry)
    if (entry.entryType === 'receipt') {
      const litres = Number(entry.litres)
      const amount = num(entry.amount) ?? (num(entry.rate) !== null ? num(entry.rate)! * litres : null)
      if (amount !== null && litres > 0) {
        const b = bought[fuel] ?? { litres: 0, amount: 0 }
        bought[fuel] = { litres: b.litres + litres, amount: b.amount + amount }
      }
    }
    stock[fuel] = round((stock[fuel] ?? 0) + change)
    const b = bought[fuel]
    const averageRate = b && b.litres > 0 ? round(b.amount / b.litres) : null
    const cost = entry.entryType === 'issue' && averageRate !== null ? round(Math.abs(change) * averageRate) : null
    const machineId = entry.machineId ?? matchLogbookName(entry.logbookMachine, machines)?.id ?? null
    return { entry, change, balance: stock[fuel], averageRate, cost, machineId }
  })
}

export interface MachineUse {
  machineId: string
  name: string
  ownership: Ownership
  ownerName: string | null
  operator: string | null
  fuelType: FuelKind
  meterUnit: 'hours' | 'km'
  /** Its hour meter reads hours and minutes, so readings are shown that way. */
  meterMinutes: boolean
  litres: number
  cost: number | null
  fills: number
  fillsWithoutMeter: number
  lastMeter: number | null
  lastFillDate: string | null
  /** Litres per hour (or per km) between the first and last meter reading at a fill in the period. */
  meterRate: number | null
  /** Hours (or km) the Fleet logbook records for the machine in the period. */
  logbookUse: number | null
  /** Litres per hour (or per km) from the logbook's hours, when the meter readings cannot give one. */
  logbookRate: number | null
  /**
   * Vehicles on an odometer (tippers, cars): mileage in km per litre, the way
   * a driver reads it, from the odometer at each fill. Null for plant.
   */
  kmPerLitre: number | null
  /** The same from the logbook's km, when the odometer readings cannot give it. */
  logbookKmPerLitre: number | null
}

export type FuelWarning =
  | { kind: 'negative_stock'; fuelType: FuelKind; date: string; balance: number }
  | { kind: 'meter_backwards'; machineId: string; name: string; date: string; reading: number; previous: number; meterUnit: 'hours' | 'km'; meterMinutes: boolean }
  /** Machines whose fills this period carry no meter reading at all, so their burn cannot be checked. */
  | { kind: 'no_meter'; machines: { machineId: string; name: string; fills: number }[] }
  | { kind: 'unlisted_machine'; logbookMachine: string; litres: number }
  /** Purchases in the period with no rate or amount: issues cannot be fully valued until they have one. */
  | { kind: 'unpriced_receipts'; fuelType: FuelKind; count: number; litres: number }

export interface FuelSummary {
  stock: Record<FuelKind, { opening: number; closing: number; now: number }>
  /** issuedCost covers only issuedPricedLitres: the litres issued once a priced purchase existed. */
  totals: Record<FuelKind, { received: number; receivedAmount: number; issued: number; issuedCost: number; issuedPricedLitres: number; adjusted: number }>
  machines: MachineUse[]
  hiredOwners: { ownerName: string; litres: number; cost: number | null; machines: string[] }[]
  /** Diesel given to staff for their own vehicles in the period, by person. Out of stock like any issue; not machine work. */
  staff: { person: string; litres: number; fills: number; cost: number | null; vehicles: string[] }[]
  warnings: FuelWarning[]
  /**
   * How long the stock lasts at the recent rate of issue: litres issued per
   * day over the last COVER_WINDOW_DAYS (or since the register began, if
   * sooner), and stock now divided by that. Null when nothing was issued.
   */
  cover: Record<FuelKind, { dailyAverage: number | null; daysOfCover: number | null; windowDays: number }>
}

export const COVER_WINDOW_DAYS = 14
const dayNumber = (iso: string) => Date.UTC(+iso.slice(0, 4), +iso.slice(5, 7) - 1, +iso.slice(8, 10)) / 86_400_000
const isoDay = (n: number) => new Date(n * 86_400_000).toISOString().slice(0, 10)

const FUELS: FuelKind[] = ['diesel', 'petrol']

/**
 * What a period looks like: stock at its start and end, what came in and went
 * out, each machine's burn, and diesel put into hired machines by firm.
 */
export function summarise<T extends LedgerInput>(rows: LedgerRow<T>[], machines: MachineInput[], from: string, to: string, logbookUse: Map<string, number> = new Map(), today: string = to): FuelSummary {
  const stock = {} as FuelSummary['stock']
  const totals = {} as FuelSummary['totals']
  for (const f of FUELS) {
    const ofFuel = rows.filter(r => r.entry.fuelType === f)
    const before = ofFuel.filter(r => r.entry.date < from)
    const upTo = ofFuel.filter(r => r.entry.date <= to)
    stock[f] = {
      opening: before.length ? before[before.length - 1].balance : 0,
      closing: upTo.length ? upTo[upTo.length - 1].balance : 0,
      now: ofFuel.length ? ofFuel[ofFuel.length - 1].balance : 0,
    }
    const inPeriod = ofFuel.filter(r => r.entry.date >= from && r.entry.date <= to)
    const receipts = inPeriod.filter(r => r.entry.entryType === 'receipt')
    const issues = inPeriod.filter(r => r.entry.entryType === 'issue')
    totals[f] = {
      received: round(receipts.reduce((s, r) => s + r.change, 0)),
      receivedAmount: round(receipts.reduce((s, r) => s + (num(r.entry.amount) ?? (num(r.entry.rate) !== null ? num(r.entry.rate)! * Number(r.entry.litres) : 0)), 0)),
      issued: round(-issues.reduce((s, r) => s + r.change, 0)),
      issuedCost: round(issues.reduce((s, r) => s + (r.cost ?? 0), 0)),
      issuedPricedLitres: round(issues.filter(r => r.cost !== null).reduce((s, r) => s - r.change, 0)),
      adjusted: round(inPeriod.filter(r => r.entry.entryType === 'adjustment').reduce((s, r) => s + r.change, 0)),
    }
  }

  const warnings: FuelWarning[] = []
  for (const f of FUELS) {
    const unpriced = rows.filter(r => r.entry.fuelType === f && r.entry.entryType === 'receipt' && r.entry.date >= from && r.entry.date <= to
      && num(r.entry.amount) === null && num(r.entry.rate) === null)
    if (unpriced.length) warnings.push({ kind: 'unpriced_receipts', fuelType: f, count: unpriced.length, litres: round(unpriced.reduce((s, r) => s + r.change, 0)) })
    const firstNegative = rows.find(r => r.entry.fuelType === f && r.balance < 0 && r.entry.date <= to)
    if (firstNegative) warnings.push({ kind: 'negative_stock', fuelType: f, date: firstNegative.entry.date, balance: firstNegative.balance })
  }

  const periodIssues = rows.filter(r => r.entry.entryType === 'issue' && r.entry.date >= from && r.entry.date <= to)
  const used: MachineUse[] = []
  const unmetered: { machineId: string; name: string; fills: number }[] = []
  for (const m of machines) {
    const mine = periodIssues.filter(r => r.machineId === m.id)
    const use = logbookUse.get(m.id) ?? null
    if (!mine.length && !use && m.active === false) continue
    const litres = round(mine.reduce((s, r) => s + Math.abs(r.change), 0))
    const costs = mine.map(r => r.cost)
    const readings = mine.filter(r => num(r.entry.meterReading) !== null)
    // Fill to fill: the fuel put in from the first reading up to (not including)
    // the last fill burns over the hours between those two readings.
    let meterRate: number | null = null
    let kmPerLitre: number | null = null
    if (readings.length >= 2) {
      const first = readings[0], last = readings[readings.length - 1]
      const span = Number(last.entry.meterReading) - Number(first.entry.meterReading)
      const burnt = mine.slice(mine.indexOf(first), mine.indexOf(last)).reduce((s, r) => s + Math.abs(r.change), 0)
      if (span > 0 && burnt > 0) {
        meterRate = round(burnt / span)
        // Worked from the raw figures, not the rounded rate: 0.29 L/km would read as 3.45 km/L, not 3.5.
        if (m.meterUnit === 'km') kmPerLitre = round(span / burnt)
      }
    }
    // A staff member's car is not plant: its meter is not asked for, so its
    // fills raise no meter warnings and it has no burn rate to check.
    const allowance = m.ownership === 'staff'
    if (allowance) { meterRate = null; kmPerLitre = null }
    for (let i = 1; i < readings.length && !allowance; i++) {
      const prev = Number(readings[i - 1].entry.meterReading), cur = Number(readings[i].entry.meterReading)
      if (cur < prev) warnings.push({ kind: 'meter_backwards', machineId: m.id, name: m.name, date: readings[i].entry.date, reading: cur, previous: prev, meterUnit: m.meterUnit, meterMinutes: m.meterUnit === 'hours' && m.meterMinutes === true })
    }
    const fillsWithoutMeter = mine.length - readings.length
    if (!allowance && mine.length && fillsWithoutMeter === mine.length) unmetered.push({ machineId: m.id, name: m.name, fills: mine.length })
    const allReadings = rows.filter(r => r.machineId === m.id && r.entry.entryType === 'issue' && num(r.entry.meterReading) !== null && r.entry.date <= to)
    used.push({
      machineId: m.id, name: m.name, ownership: m.ownership, ownerName: m.ownerName ?? null, operator: m.operator ?? null,
      fuelType: m.fuelType, meterUnit: m.meterUnit, meterMinutes: m.meterUnit === 'hours' && m.meterMinutes === true,
      litres,
      cost: !mine.length ? 0 : costs.every(c => c !== null) ? round(costs.reduce((s, c) => s + (c ?? 0), 0)) : null,
      fills: mine.length, fillsWithoutMeter,
      lastMeter: allReadings.length ? Number(allReadings[allReadings.length - 1].entry.meterReading) : null,
      lastFillDate: mine.length ? mine[mine.length - 1].entry.date : null,
      meterRate,
      logbookUse: use,
      logbookRate: !allowance && meterRate === null && use && use > 0 && litres > 0 ? round(litres / use) : null,
      kmPerLitre,
      logbookKmPerLitre: !allowance && m.meterUnit === 'km' && meterRate === null && use && use > 0 && litres > 0 ? round(use / litres) : null,
    })
  }

  if (unmetered.length) warnings.push({ kind: 'no_meter', machines: unmetered })

  const unlisted = new Map<string, number>()
  for (const r of periodIssues) {
    if (r.machineId) continue
    const name = r.entry.logbookMachine?.trim() || 'Not named'
    unlisted.set(name, round((unlisted.get(name) ?? 0) + Math.abs(r.change)))
  }
  for (const [logbookMachine, litres] of unlisted) warnings.push({ kind: 'unlisted_machine', logbookMachine, litres })

  const owners = new Map<string, { ownerName: string; litres: number; cost: number | null; machines: string[] }>()
  for (const u of used) {
    if (u.ownership !== 'hired' || !u.litres) continue
    const key = u.ownerName?.trim() || 'Hire firm not named'
    const o = owners.get(key) ?? { ownerName: key, litres: 0, cost: 0, machines: [] }
    o.litres = round(o.litres + u.litres)
    o.cost = o.cost === null || u.cost === null ? null : round(o.cost + u.cost)
    o.machines.push(u.name)
    owners.set(key, o)
  }

  const staff = new Map<string, FuelSummary['staff'][number]>()
  for (const u of used) {
    if (u.ownership !== 'staff' || !u.litres) continue
    const key = u.ownerName?.trim() || u.operator?.trim() || 'Staff member not named'
    const p = staff.get(key) ?? { person: key, litres: 0, fills: 0, cost: 0, vehicles: [] }
    p.litres = round(p.litres + u.litres)
    p.fills += u.fills
    p.cost = p.cost === null || u.cost === null ? null : round(p.cost + u.cost)
    p.vehicles.push(u.name)
    staff.set(key, p)
  }

  const cover = {} as FuelSummary['cover']
  for (const f of FUELS) {
    const ofFuel = rows.filter(r => r.entry.fuelType === f && r.entry.date <= today)
    if (!ofFuel.length) { cover[f] = { dailyAverage: null, daysOfCover: null, windowDays: 0 }; continue }
    const start = isoDay(Math.max(dayNumber(today) - (COVER_WINDOW_DAYS - 1), dayNumber(ofFuel[0].entry.date)))
    const windowDays = dayNumber(today) - dayNumber(start) + 1
    const issued = ofFuel.filter(r => r.entry.entryType === 'issue' && r.entry.date >= start).reduce((s, r) => s - r.change, 0)
    const dailyAverage = issued > 0 ? round(issued / windowDays, 1) : null
    const now = ofFuel[ofFuel.length - 1].balance
    cover[f] = { dailyAverage, daysOfCover: dailyAverage ? round(Math.max(0, now) / dailyAverage, 1) : null, windowDays }
  }

  return { stock, totals, machines: used, hiredOwners: [...owners.values()], staff: [...staff.values()], warnings, cover }
}

/** Keeps only the warnings that belong to one fuel register (diesel or petrol). */
export function warningsForFuel(
  warnings: FuelWarning[],
  machines: Pick<MachineInput, 'id' | 'fuelType'>[],
  fuel: FuelKind,
): FuelWarning[] {
  const fuelOf = new Map(machines.map(m => [m.id, m.fuelType]))
  const out: FuelWarning[] = []
  for (const w of warnings) {
    if (w.kind === 'negative_stock' || w.kind === 'unpriced_receipts') {
      if (w.fuelType === fuel) out.push(w)
    } else if (w.kind === 'meter_backwards') {
      if ((fuelOf.get(w.machineId) ?? 'diesel') === fuel) out.push(w)
    } else if (w.kind === 'no_meter') {
      const list = w.machines.filter(m => (fuelOf.get(m.machineId) ?? 'diesel') === fuel)
      if (list.length) out.push({ kind: 'no_meter', machines: list })
    } else if (w.kind === 'unlisted_machine') {
      if (fuel === 'diesel') out.push(w)
    }
  }
  return out
}
