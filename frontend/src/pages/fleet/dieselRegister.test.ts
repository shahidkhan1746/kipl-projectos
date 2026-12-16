import { describe, expect, it } from 'vitest'
import type { FuelMachine, FuelRegister, FuelRow, PumpAccount } from '@/api/fuel.api'
import { burnRate, coverLevel, coverText, dailySeries, describeWarning, FUEL_WORDS, fuelView, litres, monthRange, perLitre, pumpStatusText, pumpSummaryLine, registerCsv, registerFileName, renderRegisterPdf, rowParty, staffLine, joinHours, meterKind, meterText, splitHours } from './dieselRegister'

const machine = (over: Partial<FuelMachine>): FuelMachine => ({
  id: 'pc210', projectId: 'p', name: 'Komatsu PC210 excavator', kind: 'Excavator', ownership: 'owned', ownerName: null, assetId: null,
  operator: 'Rinku', fuelType: 'diesel', meterUnit: 'hours', meterMinutes: false, logbookNames: 'PC210', active: true, ...over,
})
const machines = [machine({}), machine({ id: 'sany', name: 'Sany excavator', ownership: 'hired', ownerName: 'Wani Infra', operator: null }),
  machine({ id: 'car', name: "Rinku's car", kind: 'Car', ownership: 'staff', ownerName: 'Rinku', meterUnit: 'km', logbookNames: null }),
  machine({ id: 'dg', name: 'Mahindra Powerol DG set', kind: 'DG set', operator: null, meterMinutes: true, logbookNames: 'DG' })]
const row = (over: Partial<FuelRow>): FuelRow => ({
  id: Math.random().toString(36), projectId: 'p', entryType: 'issue', fuelType: 'diesel', date: '2026-11-22', litres: 200,
  rate: null, amount: null, supplier: null, billNo: null, machineId: 'pc210', operator: 'Rinku', meterReading: null,
  logbookMachine: null, fleetLogId: null, remarks: null, photoUrl: null, recordedByName: 'Site Engineer', createdAt: '2026-11-22T06:00:00Z',
  voidedAt: null, voidedByName: null, voidReason: null, supplierId: null, balance: 400, cost: null, averageRate: null, ...over,
})
/** The Hazratbal Filling Station account as the sheet left it on 25 Nov 2026. */
const pump = (over: Partial<PumpAccount> = {}): PumpAccount => ({
  supplier: { id: 'hfs', name: 'Hazratbal Filling Station', rate: 96.42 },
  paid: 736229, taken: 294081, litresTaken: 3050, balance: 442148, balanceLitres: 4585, daysCovered: 44.6, warning: null,
  lastPayment: { date: '2026-11-25', amount: 500000, mode: 'NEFT', reference: '814629437' }, lines: [], ...over,
})
const register = (entries: FuelRow[]): FuelRegister => ({
  from: '2026-11-01', to: '2026-11-23', today: '2026-11-23', machines, entries, voided: [],
  suppliers: [{ id: 'hfs', projectId: 'p', name: 'Hazratbal Filling Station', rate: 96.42, isDefault: true, active: true }], pump: pump(),
  summary: {
    stock: { diesel: { opening: 0, closing: 300, now: 300 }, petrol: { opening: 0, closing: 0, now: 0 } },
    totals: { diesel: { received: 1000, receivedAmount: 0, issued: 720, issuedCost: 0, issuedPricedLitres: 0, adjusted: 20 }, petrol: { received: 0, receivedAmount: 0, issued: 0, issuedCost: 0, issuedPricedLitres: 0, adjusted: 0 } },
    machines: [{ machineId: 'pc210', name: 'Komatsu PC210 excavator', ownership: 'owned', ownerName: null, operator: 'Rinku', fuelType: 'diesel', meterUnit: 'hours', litres: 400, cost: null, fills: 2, fillsWithoutMeter: 2, lastMeter: null, lastFillDate: '2026-11-22', meterRate: null, logbookUse: null, logbookRate: null, kmPerLitre: null, logbookKmPerLitre: null }],
    hiredOwners: [{ ownerName: 'Wani Infra', litres: 250, cost: null, machines: ['Sany excavator', 'Road roller'] }],
    staff: [{ person: 'Rinku', litres: 20, fills: 2, cost: 1928.4, vehicles: ["Rinku's car"] }],
    warnings: [],
    cover: { diesel: { dailyAverage: 180, daysOfCover: 1.7, windowDays: 4 }, petrol: { dailyAverage: null, daysOfCover: null, windowDays: 0 } },
  },
})

describe('month range', () => {
  it('runs to the end of a finished month and to today in the current one', () => {
    expect(monthRange('2026-10', '2026-11-23')).toEqual({ from: '2026-10-01', to: '2026-10-31' })
    expect(monthRange('2026-11', '2026-11-23')).toEqual({ from: '2026-11-01', to: '2026-11-23' })
    expect(monthRange('2028-02', '2028-12-01')).toEqual({ from: '2028-02-01', to: '2028-02-29' })
  })
})

describe('register text', () => {
  const byId = new Map(machines.map(m => [m.id, m]))
  it('names the machine, the hire firm, or the supplier', () => {
    expect(rowParty(row({}), byId)).toBe('Komatsu PC210 excavator')
    expect(rowParty(row({ machineId: 'sany' }), byId)).toBe('Sany excavator (Wani Infra)')
    expect(rowParty(row({ machineId: 'car', litres: 10 }), byId)).toBe("Rinku's car (staff allowance)")
    expect(rowParty(row({ machineId: null, logbookMachine: 'Tipper' }), byId)).toBe('Tipper (not on the machine list)')
    expect(rowParty(row({ entryType: 'receipt', machineId: null, supplier: 'HP pump, Nishat', billNo: '448' }), byId)).toBe('HP pump, Nishat · Bill 448')
  })

  it('says where a consumption figure came from, or what is missing', () => {
    expect(burnRate({ meterRate: 11.67, logbookRate: null, logbookUse: null, litres: 350, meterUnit: 'hours', fills: 3 })).toEqual({ value: '11.67 L/hr', basis: 'From meter readings at each fill' })
    expect(burnRate({ meterRate: null, logbookRate: 12.5, logbookUse: 32, litres: 400, meterUnit: 'hours', fills: 2 }).basis).toBe('400 L over 32 logged hours. Only right if every working day is in the logbook')
    expect(burnRate({ meterRate: null, logbookRate: null, logbookUse: null, litres: 400, meterUnit: 'hours', fills: 2 })).toEqual({ value: 'Not known', basis: 'Record the hour meter at each fill' })
    // A tipper reads in km per litre, its mileage, never litres per hour.
    expect(burnRate({ meterRate: 0.29, kmPerLitre: 3.5, logbookRate: null, logbookKmPerLitre: null, logbookUse: null, litres: 130, meterUnit: 'km', fills: 2 })).toEqual({ value: '3.5 km/L', basis: 'Mileage from the odometer at each fill' })
    expect(burnRate({ meterRate: null, kmPerLitre: null, logbookRate: 0.13, logbookKmPerLitre: 7.54, logbookUse: 980, litres: 130, meterUnit: 'km', fills: 2 })).toEqual({ value: '7.54 km/L', basis: '980 km logged on 130 L. Only right if every trip is in the logbook' })
    expect(burnRate({ meterRate: null, kmPerLitre: null, logbookRate: null, logbookKmPerLitre: null, logbookUse: null, litres: 70, meterUnit: 'km', fills: 1 })).toEqual({ value: 'Not known', basis: 'Record the odometer at each fill' })
    // One reading taken: say a second is needed, not that the reading was missed.
    expect(burnRate({ meterRate: null, kmPerLitre: null, logbookRate: null, logbookKmPerLitre: null, logbookUse: null, litres: 60, meterUnit: 'km', fills: 1, fillsWithoutMeter: 0 }).basis).toBe('One odometer reading this month: the next fill with a reading gives the mileage')
    expect(burnRate({ meterRate: null, logbookRate: null, logbookUse: null, litres: 200, meterUnit: 'hours', fills: 2, fillsWithoutMeter: 1 }).basis).toBe('One hour meter reading this month: the next fill with a reading gives the burn')
  })

  it('explains each warning in words', () => {
    expect(describeWarning({ kind: 'negative_stock', fuelType: 'diesel', date: '2026-11-22', balance: -20 })).toContain('below zero (-20 L)')
    expect(describeWarning({ kind: 'unlisted_machine', logbookMachine: 'Tipper', litres: 5 })).toContain('"Tipper"')
    expect(describeWarning({ kind: 'no_meter', machines: [{ machineId: 'a', name: 'JCB', fills: 2 }, { machineId: 'b', name: 'Road roller', fills: 1 }] })).toBe('No meter reading at any fill for JCB, Road roller, so their consumption cannot be checked. Record the meter each time.')
    expect(describeWarning({ kind: 'unpriced_receipts', fuelType: 'diesel', count: 2, litres: 1000 })).toBe('2 diesel purchases this month (1,000 L) have no rate, so the diesel issued cannot be fully costed. Edit them and enter the rate from the bill.')
    expect(litres(1234.5)).toBe('1,234.5 L')
  })
})

describe('exports', () => {
  const reg = register([
    row({ entryType: 'adjustment', machineId: null, litres: 20, balance: 20, remarks: 'Opening stock' }),
    row({ entryType: 'receipt', machineId: null, litres: 400, balance: 420, rate: 92.5, amount: 37000 }),
    row({ litres: 200, balance: 220, remarks: '=HYPERLINK("x")' }),
  ])

  it('writes the register as a spreadsheet with in, out and balance, and defuses formulas', () => {
    const lines = registerCsv(reg).split('\r\n')
    expect(lines[0]).toContain('Litres in,Litres out,Balance')
    expect(lines[1]).toContain('Stock adjustment,Opening stock,Rinku,20,,20')
    expect(lines[2]).toMatch(/,Purchased,Supplier not recorded,[^,]*,400,,420,/)
    expect(lines[3]).toContain('Issued,Komatsu PC210 excavator,Rinku,,200,220')
    expect(lines[3]).toContain(`"'=HYPERLINK(""x"")"`)
  })

  it('prints the month with the hired-machine total and signatures', () => {
    const text = renderRegisterPdf(reg, { projectName: 'Dal Lake Sewerage Scheme', month: '2026-11', now: new Date(2026, 10, 23) }).output()
    expect(text).toContain('DIESEL REGISTER')
    expect(text).toContain('Into Wani Infra')
    expect(text).toContain('Store keeper')
    expect(text).toContain('Rs 37,000')
    expect(text).toContain('Cost shown only where the purchase rate is known')
    expect(text).toContain('PUMP ACCOUNT')
    expect(text).toContain('GIVEN TO STAFF')
    expect(text).toContain('Rinku: 20 L in 2 fills')
    expect(text).toContain('Rs 1,928')
    expect(text).toContain('Rs 4,42,148 left')
    expect(registerFileName('2026-11', 'pdf')).toBe('KIPL-diesel-register-2026-11.pdf')
  })
})

describe('stock gauge and trend', () => {
  it('bands the days of diesel left: low under 2, watch under 4', () => {
    expect([coverLevel(1.7), coverLevel(3.9), coverLevel(4), coverLevel(null)]).toEqual(['low', 'watch', 'good', 'unknown'])
  })

  it('says how long the stock lasts and roughly when it runs out', () => {
    expect(coverText({ dailyAverage: 180, daysOfCover: 1.7, windowDays: 4 }, '2026-11-24')).toBe('About 1.7 days at 180 L a day: runs out around 25 Nov')
    expect(coverText({ dailyAverage: null, daysOfCover: null, windowDays: 14 }, '2026-12-31')).toBe('No diesel issued in the last 14 days, so no rate to go on')
  })

  it('gives the stock at the end of each day, starting where the register starts', () => {
    const reg = register([
      row({ entryType: 'adjustment', machineId: null, date: '2026-11-20', litres: 20, balance: 20 }),
      row({ entryType: 'receipt', machineId: null, date: '2026-11-20', litres: 400, balance: 420 }),
      row({ date: '2026-11-20', litres: 200, balance: 220 }),
      row({ date: '2026-11-22', litres: 200, balance: 20 }),
    ])
    const days = dailySeries({ ...reg, to: '2026-11-23' })
    expect(days.map(d => [d.date, d.balance, d.issued, d.purchased])).toEqual([
      ['2026-11-20', 220, 200, 400],
      ['2026-11-21', 220, 0, 0],
      ['2026-11-22', 20, 200, 0],
      ['2026-11-23', 20, 0, 0],
    ])
  })
})

describe('pump account', () => {
  it('sums up the advance, with the rate in paise', () => {
    expect(perLitre(96.42)).toBe('96.42')
    expect(perLitre(97)).toBe('97.00')
    expect(pumpSummaryLine(pump())).toBe('Hazratbal Filling Station: ₹7,36,229 paid, 3,050 L taken worth ₹2,94,081, ₹4,42,148 left (about 4,585 L at ₹96.42 a litre).')
    expect(pumpSummaryLine(pump(), true)).toContain('Rs 4,42,148 left (about 4,585 L at Rs 96.42 a litre)')
    expect(pumpSummaryLine(pump({ balance: -36229, balanceLitres: 0, warning: 'overdrawn' }))).toContain('₹36,229 owed to the pump.')
  })

  it('says what the advance means in days, and when to top it up or pay', () => {
    expect(pumpStatusText(pump())).toBe('About 4,585 L of diesel paid for: about 44 days at the recent rate.')
    expect(pumpStatusText(pump({ balanceLitres: 518, daysCovered: 3.6, warning: 'low' }))).toBe('About 518 L of diesel paid for: only 3.6 days at the recent rate. Top up the advance.')
    expect(pumpStatusText(pump({ balance: -36229, warning: 'overdrawn' }))).toBe('More diesel taken than paid for: ₹36,229 owed to Hazratbal Filling Station. Pay before the next delivery.')
    expect(pumpStatusText(pump({ daysCovered: null }))).toBe('About 4,585 L of diesel paid for.')
    expect(pumpStatusText(pump({ supplier: { id: 'hfs', name: 'HFS', rate: null }, balanceLitres: null }))).toBe('Set the pump rate to see how much diesel the advance buys.')
  })
})

describe('staff allowances', () => {
  it('lists diesel given to a staff member for their own vehicle', () => {
    expect(staffLine({ person: 'Rinku', litres: 30, fills: 3, cost: 2892.6, vehicles: ["Rinku's car"] }))
      .toBe("Rinku: 30 L in 3 fills (₹2,893) for Rinku's car, a staff member's own vehicle.")
    expect(staffLine({ person: 'Rinku', litres: 10, fills: 1, cost: null, vehicles: ["Rinku's car"] })).toBe("Rinku: 10 L in 1 fill for Rinku's car, a staff member's own vehicle.")
  })
})

describe('meters as they read: the DG in hours and minutes, the excavators in decimal hours, vehicles in km', () => {
  const DG = { meterUnit: 'hours', meterMinutes: true } as const
  const EXCAVATOR = { meterUnit: 'hours', meterMinutes: false } as const
  it('reads the DG panel\'s "1094 hrs 48 min" as 1094.8 hours, and every minute back again', () => {
    expect(joinHours(1094, 48)).toBe(1094.8)
    expect(splitHours(1094.8)).toEqual({ hours: 1094, minutes: 48 })
    for (let m = 0; m < 60; m++) expect(splitHours(joinHours(1094, m))).toEqual({ hours: 1094, minutes: m })
    expect(meterText(1094.8, DG)).toBe('1,094 h 48 min')
    expect(meterText(null, DG)).toBe('')
  })

  it("shows an excavator's hour meter as it reads, 7644.5, never as minutes", () => {
    expect(meterText(7644.5, EXCAVATOR)).toBe('7,644.5 h')
    expect(meterText(7644, EXCAVATOR)).toBe('7,644 h')
    expect(meterText(41445, { meterUnit: 'km' })).toBe('41,445 km')
    // A logbook vehicle not on the machine list: its unit is not known, so the number stays as it is.
    expect(meterText(41445, undefined)).toBe('41,445')
  })

  it('tells the three kinds of meter apart; hours and minutes means nothing on an odometer', () => {
    expect(meterKind(DG)).toBe('hm')
    expect(meterKind(EXCAVATOR)).toBe('hours')
    expect(meterKind({ meterUnit: 'hours', meterMinutes: null })).toBe('hours')
    expect(meterKind({ meterUnit: 'km', meterMinutes: true })).toBe('km')
  })

  it('goes by the name when the server sends no setting (the previous release), so the DG is never taken for decimal hours', () => {
    expect(meterKind({ meterUnit: 'hours', name: 'Mahindra Powerol DG set' })).toBe('hm')
    expect(meterKind({ meterUnit: 'hours', name: 'Second one', kind: 'Generator' })).toBe('hm')
    expect(meterKind({ meterUnit: 'hours', name: 'Komatsu PC210 excavator' })).toBe('hours')
    // A setting, once there, wins over the name.
    expect(meterKind({ meterUnit: 'hours', meterMinutes: false, name: 'DG set' })).toBe('hours')
    expect(describeWarning({ kind: 'meter_backwards', machineId: 'dg', name: 'DG set', date: '2026-12-05', reading: 1094.5, previous: 1094.8, meterUnit: 'hours' }))
      .toBe('DG set: the meter reads 1,094 h 30 min on 05 Dec, lower than the 1,094 h 48 min before it.')
  })

  it('words a meter going backwards the way that meter reads', () => {
    expect(describeWarning({ kind: 'meter_backwards', machineId: 'dg', name: 'DG set', date: '2026-12-05', reading: 1094.5, previous: 1094.8, meterUnit: 'hours', meterMinutes: true }))
      .toBe('DG set: the meter reads 1,094 h 30 min on 05 Dec, lower than the 1,094 h 48 min before it.')
    expect(describeWarning({ kind: 'meter_backwards', machineId: 'pc210', name: 'Komatsu', date: '2026-12-05', reading: 7640, previous: 7644.5, meterUnit: 'hours', meterMinutes: false }))
      .toBe('Komatsu: the meter reads 7,640 h on 05 Dec, lower than the 7,644.5 h before it.')
  })

  it('writes each reading in the spreadsheet the way its meter reads', () => {
    const reg = register([row({ litres: 30, balance: 570, machineId: 'dg', meterReading: 1094.8 }), row({ litres: 40, balance: 530, meterReading: 7644.5 })])
    const lines = registerCsv(reg).split('\r\n')
    expect(lines[1]).toContain('"1,094 h 48 min"')
    expect(lines[2]).toContain('"7,644.5 h"')
  })
})

describe('fuelView: the diesel and petrol registers from one ledger', () => {
  const use = (over: Record<string, unknown>) => ({ machineId: 'x', name: 'X', ownership: 'owned', ownerName: null, operator: null, fuelType: 'diesel', meterUnit: 'hours', litres: 0, cost: null, fills: 0, fillsWithoutMeter: 0, lastMeter: null, lastFillDate: null, meterRate: null, logbookUse: null, logbookRate: null, kmPerLitre: null, logbookKmPerLitre: null, ...over }) as FuelRegister['summary']['machines'][number]
  const mixed = (): FuelRegister => {
    const r = register([
      row({ id: 'd1', fuelType: 'diesel', litres: 200 }),
      row({ id: 'p1', fuelType: 'petrol', entryType: 'receipt', machineId: null, litres: 40, balance: 40 }),
      row({ id: 'p2', fuelType: 'petrol', machineId: 'vib', litres: 5, balance: 35 }),
    ])
    r.machines = [...machines, machine({ id: 'vib', name: 'Needle vibrator', fuelType: 'petrol', operator: null }), machine({ id: 'bike', name: 'Site bike', fuelType: 'petrol', ownership: 'hired', ownerName: 'Bhat Rentals', meterUnit: 'km' })]
    r.summary.machines = [
      use({ machineId: 'pc210', name: 'Komatsu PC210 excavator', litres: 200, cost: 19284, fills: 1 }),
      use({ machineId: 'vib', name: 'Needle vibrator', fuelType: 'petrol', litres: 5, cost: 517.5, fills: 1 }),
      use({ machineId: 'bike', name: 'Site bike', fuelType: 'petrol', ownership: 'hired', ownerName: 'Bhat Rentals', litres: 3, cost: 310.5, fills: 1 }),
    ]
    r.summary.hiredOwners = [...r.summary.hiredOwners, { ownerName: 'Bhat Rentals', fuelType: 'petrol', litres: 3, cost: 310.5, machines: ['Site bike'] }]
    r.summary.warnings = [
      { kind: 'negative_stock', fuelType: 'petrol', date: '2026-11-20', balance: -5 },
      { kind: 'no_meter', machines: [{ machineId: 'pc210', name: 'Komatsu PC210 excavator', fills: 1 }, { machineId: 'vib', name: 'Needle vibrator', fills: 1 }] },
      { kind: 'unlisted_machine', logbookMachine: 'JCB', litres: 30 },
    ]
    return r
  }

  it('shows each register its own fuel only', () => {
    const petrol = fuelView(mixed(), 'petrol')
    expect(petrol.entries.map(e => e.id)).toEqual(['p1', 'p2'])
    expect(petrol.summary.machines.map(m => m.name)).toEqual(['Needle vibrator', 'Site bike'])
    expect(petrol.summary.hiredOwners).toEqual([{ ownerName: 'Bhat Rentals', fuelType: 'petrol', litres: 3, cost: 310.5, machines: ['Site bike'] }])
    expect(petrol.summary.staff).toEqual([])
    const diesel = fuelView(mixed(), 'diesel')
    expect(diesel.entries.map(e => e.id)).toEqual(['d1'])
    // A line with no fuel, from an older server, is diesel.
    expect(diesel.summary.hiredOwners.map(o => o.ownerName)).toEqual(['Wani Infra'])
    expect(diesel.summary.staff.map(p => p.person)).toEqual(['Rinku'])
  })

  it('keeps the pump account with diesel, and each warning with its fuel', () => {
    expect(fuelView(mixed(), 'petrol').pump).toBeNull()
    expect(fuelView(mixed(), 'diesel').pump).not.toBeNull()
    const pw = fuelView(mixed(), 'petrol').summary.warnings
    expect(pw.map(w => w.kind)).toEqual(['negative_stock', 'no_meter'])
    expect(pw[1]).toMatchObject({ machines: [{ machineId: 'vib' }] })
    expect(fuelView(mixed(), 'diesel').summary.warnings.map(w => w.kind)).toEqual(['no_meter', 'unlisted_machine'])
  })

  it('names the petrol register in its PDF and files', () => {
    expect(registerFileName('2026-12', 'pdf', 'petrol')).toBe('KIPL-petrol-register-2026-12.pdf')
    expect(registerFileName('2026-12', 'csv')).toBe('KIPL-diesel-register-2026-12.csv')
    expect(FUEL_WORDS.petrol.name).toBe('Petrol')
  })
})
