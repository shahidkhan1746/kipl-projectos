import { monthBounds, monthlyReport, shiftMonth, type ReportEntry } from './fuel-report'
import { pumpAccount } from './pump-math'
import type { MachineInput } from './fuel-math'

const machines: MachineInput[] = [
  { id: 'ex', name: 'EX-01', ownership: 'owned', fuelType: 'diesel', meterUnit: 'hours' },
  { id: 'tip', name: 'TIP-1', ownership: 'hired', ownerName: 'Bhat Transport', fuelType: 'diesel', meterUnit: 'km' },
  { id: 'car', name: 'Swift', ownership: 'staff', ownerName: 'Bilal Ahmad', fuelType: 'diesel', meterUnit: 'km' },
]

let seq = 0
const receipt = (date: string, litres: number, price: { rate?: number; amount?: number }, billNo?: string): ReportEntry => ({
  id: `r${++seq}`, entryType: 'receipt', fuelType: 'diesel', date, litres, rate: price.rate ?? null, amount: price.amount ?? null,
  billNo: billNo ?? null, supplierId: 'hfs', createdAt: `${date}T08:00:00Z`,
})
const issue = (date: string, machineId: string, litres: number, meterReading?: number): ReportEntry => ({
  id: `i${++seq}`, entryType: 'issue', fuelType: 'diesel', date, litres, machineId, meterReading: meterReading ?? null,
  createdAt: `${date}T10:00:00Z`,
})

const entries: ReportEntry[] = [
  // October: 1000 L at 92; EX-01 burns 100 L over 10 hours = 10 L/hr.
  receipt('2026-10-01', 1000, { rate: 92 }, '4901'),
  issue('2026-10-02', 'ex', 100, 1000),
  issue('2026-10-20', 'ex', 100, 1010),
  // November: 2000 L at 95, then 600 L billed as an amount only.
  receipt('2026-11-01', 2000, { rate: 95, amount: 190000 }, '5101'),
  receipt('2026-11-15', 600, { amount: 57852 }, '5437'),
  // EX-01: 240 L over 20 hours = 12 L/hr, a fifth worse than October.
  issue('2026-11-02', 'ex', 120, 1020),
  issue('2026-11-12', 'ex', 120, 1030),
  issue('2026-11-22', 'ex', 120, 1040),
  // A hired tipper: 50 L over 200 km = 4 km/L.
  issue('2026-11-05', 'tip', 50, 10000),
  issue('2026-11-25', 'tip', 50, 10200),
  // A staff car's allowance.
  issue('2026-11-10', 'car', 20),
]

const pump = pumpAccount(
  { id: 'hfs', name: 'Hazratbal Filling Station', rate: 96.42 },
  [
    { id: 'p1', entryType: 'payment', date: '2026-10-01', createdAt: '2026-10-01T07:00:00Z', amount: 100000, litres: null, rate: null, mode: 'NEFT', reference: '111', remarks: null, recordedByName: null },
    { id: 'p2', entryType: 'payment', date: '2026-11-03', createdAt: '2026-11-03T07:00:00Z', amount: 200000, litres: null, rate: null, mode: 'NEFT', reference: '222', remarks: null, recordedByName: null },
  ],
  entries.filter(e => e.entryType === 'receipt').map(e => ({
    id: e.id, date: e.date, createdAt: e.createdAt!, litres: Number(e.litres),
    rate: e.rate == null ? null : Number(e.rate), amount: e.amount == null ? null : Number(e.amount), billNo: e.billNo ?? null, remarks: null,
  })),
  50,
)

const november = () => monthlyReport({
  month: '2026-11', today: '2026-12-09', entries, machines,
  logbookUse: new Map(), previousLogbookUse: new Map(), pump,
  supplierNames: new Map([['hfs', 'Hazratbal Filling Station']]),
})

describe('month arithmetic', () => {
  it('moves across a year and knows a leap February', () => {
    expect(shiftMonth('2026-01', -1)).toBe('2025-12')
    expect(shiftMonth('2026-11', 2)).toBe('2027-01')
    expect(monthBounds('2028-02')).toEqual({ from: '2028-02-01', to: '2028-02-29' })
    expect(monthBounds('2026-11')).toEqual({ from: '2026-11-01', to: '2026-11-30' })
  })
})

describe('monthlyReport', () => {
  it('covers the whole of a finished month', () => {
    const r = november()
    expect([r.from, r.to, r.inProgress, r.previousMonth]).toEqual(['2026-11-01', '2026-11-30', false, '2026-10'])
    expect(r.daily).toHaveLength(30)
  })

  it('stops at today in the month in progress', () => {
    const r = monthlyReport({ month: '2026-12', today: '2026-12-09', entries, machines, logbookUse: new Map(), previousLogbookUse: new Map(), pump })
    expect(r.to).toBe('2026-12-09')
    expect(r.inProgress).toBe(true)
    expect(r.daily).toHaveLength(9)
    // The November pump account ended overdrawn, so it covers no days; a
    // funded one carries its cover into the month in progress.
    const funded = { ...pump, balance: 48210, balanceLitres: 500, daysCovered: 10 }
    const live = monthlyReport({ month: '2026-12', today: '2026-12-09', entries, machines, logbookUse: new Map(), previousLogbookUse: new Map(), pump: funded })
    expect(live.pump?.daysCovered).toBe(10)
    expect(live.pump?.balanceLitres).toBe(500)
    // A finished month says nothing about today's cover.
    expect(monthlyReport({ month: '2026-11', today: '2026-12-09', entries, machines, logbookUse: new Map(), previousLogbookUse: new Map(), pump: funded }).pump?.daysCovered).toBeNull()
    // Nine days of December against the same nine days of November, not all thirty.
    expect(r.previousTo).toBe('2026-11-09')
    // By the 9th: EX-01's 120 L on the 2nd and the tipper's 50 L on the 5th.
    expect(r.previous).toMatchObject({ month: '2026-11', received: 2000, issued: 170 })
  })

  it('compares the 31st with the last day of a shorter month', () => {
    const r = monthlyReport({ month: '2026-12', today: '2026-12-31', entries, machines, logbookUse: new Map(), previousLogbookUse: new Map(), pump: null })
    expect(r.previousTo).toBe('2026-11-30')
  })

  it('walks the stock day by day from the opening balance', () => {
    const r = november()
    expect(r.summary.stock.diesel.opening).toBe(800)
    expect(r.daily[0]).toEqual({ date: '2026-11-01', received: 2000, issued: 0, balance: 2800 })
    expect(r.daily[1]).toEqual({ date: '2026-11-02', received: 0, issued: 120, balance: 2680 })
    // A quiet day carries the last balance forward.
    expect(r.daily[2].balance).toBe(2680)
    expect(r.daily[29].balance).toBe(r.summary.stock.diesel.closing)
  })

  it('lists purchases with a rate even when only the amount was billed', () => {
    const r = november()
    expect(r.purchases.map(p => [p.billNo, p.litres, p.rate, p.amount, p.supplier])).toEqual([
      ['5101', 2000, 95, 190000, 'Hazratbal Filling Station'],
      ['5437', 600, 96.42, 57852, 'Hazratbal Filling Station'],
    ])
    // Weighted by litres, not the mean of two rates.
    expect(r.rates).toEqual({ average: 95.33, min: 95, max: 96.42, first: 95, last: 96.42 })
  })

  it('compares each machine with last month and calls out one burning worse', () => {
    const r = november()
    const ex = r.machines.find(m => m.name === 'EX-01')!
    expect([ex.rate, ex.previousRate, ex.worseBy, ex.flag, ex.unit]).toEqual([12, 10, 0.2, 'worse_than_usual', 'L/hr'])
    expect(ex.costPerUnit).toBeCloseTo((ex.cost! / ex.litres) * 12, 2)
    const tip = r.machines.find(m => m.name === 'TIP-1')!
    expect([tip.rate, tip.unit, tip.previousRate, tip.flag]).toEqual([4, 'km/L', null, null])
    expect(tip.costPerUnit).toBeCloseTo(tip.cost! / tip.litres / 4, 2)
    // A staff car's allowance is not machine work.
    expect(r.machines.find(m => m.name === 'Swift')).toBeUndefined()
    // Costliest first, each with its share of the month's diesel value; the
    // staff car's allowance is the rest.
    expect(r.machines[0].name).toBe('EX-01')
    const value = r.summary.totals.diesel.issuedCost
    for (const m of r.machines) {
      expect(m.share).toBeGreaterThan(0)
      expect(m.share).toBeCloseTo(m.cost! / value, 4)
    }
    const car = r.recoverable.staff[0].cost!
    expect(r.machines.reduce((s, m) => s + m.cost!, 0) + car).toBeCloseTo(value, 1)
  })

  it('reads km/L the right way round: fewer km per litre is worse', () => {
    const later: ReportEntry[] = [
      ...entries,
      issue('2026-12-02', 'tip', 50, 10300),
      issue('2026-12-08', 'tip', 50, 10450), // 150 km on 50 L = 3 km/L, down from 4
    ]
    const r = monthlyReport({ month: '2026-12', today: '2026-12-09', entries: later, machines, logbookUse: new Map(), previousLogbookUse: new Map(), pump: null })
    const tip = r.machines.find(m => m.name === 'TIP-1')!
    expect([tip.rate, tip.previousRate, tip.worseBy, tip.flag]).toEqual([3, 4, 0.25, 'worse_than_usual'])
  })

  it('totals what is owed back by hire firms and given to staff', () => {
    const r = november()
    expect(r.recoverable.firms.map(f => [f.ownerName, f.litres])).toEqual([['Bhat Transport', 100]])
    expect(r.recoverable.staff.map(s => [s.person, s.litres])).toEqual([['Bilal Ahmad', 20]])
    // Hire firms are deducted from their bills; staff allowances are not recovered, so they are totalled apart.
    expect(r.recoverable.firmsTotal).toBeCloseTo(r.recoverable.firms[0].cost ?? 0, 2)
    expect(r.recoverable.staffTotal).toBeCloseTo(r.recoverable.staff[0].cost ?? 0, 2)
  })

  it('carries the pump account from its October balance through November', () => {
    const r = november()
    // 100000 paid in October, 92000 taken: 8000 carried in.
    expect(r.pump).toMatchObject({
      supplier: 'Hazratbal Filling Station',
      opening: 8000,
      paid: 200000,
      payments: 1,
      taken: 247852,
      litresTaken: 2600,
      closing: -39852,
      daysCovered: null,
    })
    expect(r.pump!.lines.map(l => l.kind)).toEqual(['purchase', 'payment', 'purchase'])
  })

  it('trends six months back, with last month on its own', () => {
    const r = november()
    expect(r.trend.map(t => t.month)).toEqual(['2026-06', '2026-07', '2026-08', '2026-09', '2026-10', '2026-11'])
    expect(r.trend[4]).toMatchObject({ received: 1000, receivedAmount: 92000, issued: 200, averageRate: 92 })
    expect(r.trend[5]).toMatchObject({ received: 2600, receivedAmount: 247852, averageRate: 95.33 })
    expect(r.trend[0]).toMatchObject({ received: 0, averageRate: null })
    expect(r.previous).toEqual(r.trend[4])
    expect(r.previousTo).toBe('2026-10-31')
  })

  it('flags a machine exactly 15% worse, as the report says it will', () => {
    // November: 12 L/hr. December: 138 L burnt over 10 h = 13.8 L/hr, 15% more.
    const fifteen: ReportEntry[] = [
      ...entries,
      issue('2026-12-02', 'ex', 138, 1050),
      issue('2026-12-08', 'ex', 100, 1060),
    ]
    const r = monthlyReport({
      month: '2026-12', today: '2026-12-09', entries: fifteen, machines,
      logbookUse: new Map(), previousLogbookUse: new Map(), pump: null,
    })
    const ex = r.machines.find(m => m.name === 'EX-01')!
    expect([ex.rate, ex.previousRate, ex.worseBy, ex.flag]).toEqual([13.8, 12, 0.15, 'worse_than_usual'])
  })

  it('keeps petrol out of the diesel machine, share and recovery figures', () => {
    const withPetrol: MachineInput[] = [
      ...machines,
      { id: 'van', name: 'Bolero JK01P0001', ownership: 'hired', ownerName: 'Bhat Transport', fuelType: 'petrol', meterUnit: 'km' },
    ]
    const petrol: ReportEntry[] = [
      ...entries,
      { id: 'pr1', entryType: 'receipt', fuelType: 'petrol', date: '2026-11-03', litres: 100, rate: 105, createdAt: '2026-11-03T08:00:00Z' },
      { id: 'pi1', entryType: 'issue', fuelType: 'petrol', date: '2026-11-04', litres: 40, machineId: 'van', createdAt: '2026-11-04T10:00:00Z' },
    ]
    const r = monthlyReport({ month: '2026-11', today: '2026-12-09', entries: petrol, machines: withPetrol, logbookUse: new Map(), previousLogbookUse: new Map(), pump: null })
    expect(r.machines.find(m => m.name.startsWith('Bolero'))).toBeUndefined()
    // Bhat Transport's 40 L of petrol is not diesel to deduct.
    expect(r.recoverable.firms.map(f => [f.ownerName, f.litres])).toEqual([['Bhat Transport', 100]])
    const value = r.summary.totals.diesel.issuedCost
    expect(r.machines.reduce((s, m) => s + (m.share ?? 0), 0)).toBeLessThanOrEqual(1)
    expect(r.machines[0].share).toBeCloseTo(r.machines[0].cost! / value, 4)
  })

  it('shows a purchase under the supplier name it was billed under', () => {
    const named: ReportEntry[] = entries.map(e => (e.billNo === '5101' ? { ...e, supplier: 'HFS Hazratbal' } : e))
    const r = monthlyReport({
      month: '2026-11', today: '2026-12-09', entries: named, machines, logbookUse: new Map(), previousLogbookUse: new Map(), pump: null,
      supplierNames: new Map([['hfs', 'Hazratbal Filling Station (renamed)']]),
    })
    expect(r.purchases.map(p => p.supplier)).toEqual(['HFS Hazratbal', 'Hazratbal Filling Station (renamed)'])
  })
})

describe('the petrol report', () => {
  const petrolMachines: MachineInput[] = [...machines, { id: 'vib', name: 'Needle vibrator', ownership: 'owned', fuelType: 'petrol', meterUnit: 'hours' }]
  const petrol: ReportEntry[] = [
    ...entries,
    { id: 'pr1', entryType: 'receipt', fuelType: 'petrol', date: '2026-11-05', litres: 40, rate: 103.5, amount: 4140, billNo: null, supplierId: null, supplier: 'Cash', createdAt: '2026-11-05T08:00:00Z' },
    { id: 'pi1', entryType: 'issue', fuelType: 'petrol', date: '2026-11-06', litres: 5, machineId: 'vib', meterReading: null, createdAt: '2026-11-06T10:00:00Z' },
  ]

  it('reads petrol alone, with no diesel in any figure and no pump statement', () => {
    const r = monthlyReport({ month: '2026-11', today: '2026-12-16', entries: petrol, machines: petrolMachines, fuel: 'petrol', logbookUse: new Map(), previousLogbookUse: new Map(), pump: null })
    expect(r.fuel).toBe('petrol')
    expect(r.purchases.map(p => [p.litres, p.amount, p.supplier])).toEqual([[40, 4140, 'Cash']])
    expect(r.machines.map(m => [m.name, m.litres])).toEqual([['Needle vibrator', 5]])
    expect(r.daily.find(d => d.date === '2026-11-06')).toMatchObject({ issued: 5, balance: 35 })
    expect(r.rates).toMatchObject({ average: 103.5 })
    expect(r.pump).toBeNull()
  })

  it('leaves the diesel report as it was', () => {
    const r = monthlyReport({ month: '2026-11', today: '2026-12-16', entries: petrol, machines: petrolMachines, logbookUse: new Map(), previousLogbookUse: new Map(), pump: null })
    expect(r.fuel).toBe('diesel')
    expect(r.purchases.every(p => p.supplier !== 'Cash')).toBe(true)
    expect(r.machines.some(m => m.name === 'Needle vibrator')).toBe(false)
  })
})

