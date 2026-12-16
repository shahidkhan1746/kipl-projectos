import { GENERATOR, LedgerInput, MachineInput, matchLogbookName, meterText, readsMinutes, runLedger, sortEntries, summarise, warningsForFuel } from './fuel-math'

const machines: MachineInput[] = [
  { id: 'pc210', name: 'Komatsu PC210 excavator', ownership: 'owned', operator: 'Rinku', fuelType: 'diesel', meterUnit: 'hours', logbookNames: 'PC210, Poclain' },
  { id: 'jcb', name: 'JCB 3DX backhoe loader', ownership: 'owned', operator: 'Yasir', fuelType: 'diesel', meterUnit: 'hours', logbookNames: 'JCB-01, JCB' },
  { id: 'sany', name: 'Sany excavator', ownership: 'hired', ownerName: 'Wani Infra', fuelType: 'diesel', meterUnit: 'hours', logbookNames: 'Sany' },
  { id: 'roller', name: 'Road roller', ownership: 'hired', ownerName: 'Wani Infra', fuelType: 'diesel', meterUnit: 'hours', logbookNames: 'Roller' },
]
let seq = 0
const e = (entryType: LedgerInput['entryType'], date: string, litres: number, more: Partial<LedgerInput> = {}): LedgerInput =>
  ({ id: `e${++seq}`, entryType, fuelType: 'diesel', date, litres, createdAt: new Date(2026, 10, 1, 0, 0, seq), ...more })

/** The site's Diesel_Log.xlsx, 20–23 Nov 2026, as entries. */
const sheet = () => [
  e('adjustment', '2026-11-20', 20),
  e('receipt', '2026-11-20', 400),
  e('issue', '2026-11-20', 200, { machineId: 'pc210' }),
  e('issue', '2026-11-22', 200, { machineId: 'pc210' }),
  e('issue', '2026-11-22', 20, { machineId: 'jcb' }),
  e('receipt', '2026-11-22', 600),
  e('issue', '2026-11-22', 200, { machineId: 'sany' }),
  e('issue', '2026-11-23', 50, { machineId: 'roller' }),
  e('issue', '2026-11-23', 50, { machineId: 'jcb' }),
]

describe('fuel ledger', () => {
  it('reproduces the paper register, ending at 300 L', () => {
    const rows = runLedger(sheet(), machines)
    expect(rows.map(r => r.balance)).toEqual([20, 420, 220, 820, 620, 600, 400, 350, 300])
    expect(rows[rows.length - 1].balance).toBe(300)
  })

  it('counts a delivery before the day\'s issues, whatever order they were typed in', () => {
    const order = sortEntries(sheet()).filter(x => x.date === '2026-11-22').map(x => x.entryType)
    expect(order).toEqual(['receipt', 'issue', 'issue', 'issue'])
  })

  it('values issues at the average rate paid so far', () => {
    const rows = runLedger([
      e('receipt', '2026-11-01', 100, { rate: 90 }),
      e('receipt', '2026-11-02', 100, { amount: 9400 }),
      e('issue', '2026-11-03', 50, { machineId: 'jcb' }),
    ], machines)
    expect(rows[2].averageRate).toBe(92)
    expect(rows[2].cost).toBe(4600)
    const totals = summarise(rows, machines, '2026-11-01', '2026-11-30').totals.diesel
    expect(totals).toMatchObject({ issued: 50, issuedCost: 4600, issuedPricedLitres: 50 })
  })

  it('leaves the cost blank until a priced purchase exists', () => {
    expect(runLedger(sheet(), machines)[2].cost).toBeNull()
  })

  it('keeps diesel and petrol stock apart', () => {
    const rows = runLedger([e('receipt', '2026-11-01', 100), e('receipt', '2026-11-01', 10, { fuelType: 'petrol' }), e('issue', '2026-11-02', 4, { fuelType: 'petrol' })])
    expect(rows.map(r => [r.entry.fuelType, r.balance])).toEqual([['diesel', 100], ['petrol', 10], ['petrol', 6]])
  })
})

describe('logbook names', () => {
  it('match however the machine ID was typed', () => {
    expect(matchLogbookName('jcb 01', machines)?.id).toBe('jcb')
    expect(matchLogbookName('PC-210', machines)?.id).toBe('pc210')
    expect(matchLogbookName('Komatsu PC210 Excavator', machines)?.id).toBe('pc210')
    expect(matchLogbookName('Tipper', machines)).toBeNull()
    expect(matchLogbookName('', machines)).toBeNull()
  })
})

describe('summary for a period', () => {
  it('gives opening and closing stock, what came in and went out, and diesel put into hired machines by firm', () => {
    const rows = runLedger(sheet(), machines)
    const s = summarise(rows, machines, '2026-11-21', '2026-11-23')
    expect(s.stock.diesel).toEqual({ opening: 220, closing: 300, now: 300 })
    expect(s.totals.diesel).toMatchObject({ received: 600, issued: 520, adjusted: 0 })
    expect(s.warnings).toContainEqual({ kind: 'unpriced_receipts', fuelType: 'diesel', count: 1, litres: 600 })
    expect(s.machines.find(m => m.machineId === 'jcb')).toMatchObject({ litres: 70, fills: 2, operator: 'Yasir' })
    expect(s.hiredOwners).toEqual([{ ownerName: 'Wani Infra', litres: 250, cost: null, machines: ['Sany excavator', 'Road roller'] }])
  })

  it('says how many days the stock lasts at the recent rate of issue', () => {
    const rows = runLedger(sheet(), machines)
    // The register began on 20 Nov: 720 L issued over the 4 days to 23 Nov.
    expect(summarise(rows, machines, '2026-11-01', '2026-11-23', new Map(), '2026-11-23').cover.diesel)
      .toEqual({ dailyAverage: 180, daysOfCover: 1.7, windowDays: 4 })
    // A fortnight later with nothing issued since, there is no rate to go on.
    expect(summarise(rows, machines, '2026-12-01', '2026-12-31', new Map(), '2026-12-31').cover.diesel)
      .toEqual({ dailyAverage: null, daysOfCover: null, windowDays: 14 })
    expect(summarise(rows, machines, '2026-11-01', '2026-11-23').cover.petrol).toEqual({ dailyAverage: null, daysOfCover: null, windowDays: 0 })
  })

  it('lists diesel given to staff for their own vehicles apart from the machines, with no meter asked for', () => {
    const withCar: MachineInput[] = [...machines, { id: 'car', name: "Rinku's car", ownership: 'staff', ownerName: 'Rinku', operator: 'Rinku', fuelType: 'diesel', meterUnit: 'km' }]
    const rows = runLedger([
      e('receipt', '2026-11-01', 1000, { rate: 96.42 }),
      e('issue', '2026-11-02', 200, { machineId: 'pc210', meterReading: 100 }),
      e('issue', '2026-11-05', 200, { machineId: 'pc210', meterReading: 116 }),
      e('issue', '2026-11-03', 10, { machineId: 'car' }),
      e('issue', '2026-11-06', 10, { machineId: 'car', meterReading: 52000 }),
      e('issue', '2026-11-07', 10, { machineId: 'car', meterReading: 51000 }),
    ], withCar)
    const s = summarise(rows, withCar, '2026-11-01', '2026-11-30')
    // Out of stock and costed like any issue: 30 L at 96.42.
    expect(s.staff).toEqual([{ person: 'Rinku', litres: 30, fills: 3, cost: 2892.6, vehicles: ["Rinku's car"] }])
    expect(s.totals.diesel.issued).toBe(430)
    expect(s.stock.diesel.closing).toBe(570)
    // Not plant: no burn rate, no meter warnings, and the Komatsu's own burn is untouched by it.
    const car = s.machines.find(m => m.machineId === 'car')!
    expect([car.ownership, car.meterRate, car.logbookRate]).toEqual(['staff', null, null])
    expect(s.warnings.filter(w => w.kind === 'no_meter' || w.kind === 'meter_backwards')).toEqual([])
    expect(s.machines.find(m => m.machineId === 'pc210')!.meterRate).toBe(12.5)
    expect(s.hiredOwners).toEqual([])
  })

  it('gives a tipper its mileage in km per litre from the odometer, and plant its litres per hour', () => {
    const fleet: MachineInput[] = [...machines, { id: 'tipper', name: 'Tipper', ownership: 'owned', fuelType: 'diesel', meterUnit: 'km', logbookNames: 'Tipper' }]
    const rows = runLedger([
      e('receipt', '2026-11-01', 1000),
      // 70 L takes it from 41,200 km to 41,445 km: 245 km on 70 L is 3.5 km/L.
      e('issue', '2026-11-02', 70, { machineId: 'tipper', meterReading: 41200 }),
      e('issue', '2026-11-06', 60, { machineId: 'tipper', meterReading: 41445 }),
      e('issue', '2026-11-02', 200, { machineId: 'pc210', meterReading: 100 }),
      e('issue', '2026-11-05', 200, { machineId: 'pc210', meterReading: 116 }),
    ], fleet)
    const s = summarise(rows, fleet, '2026-11-01', '2026-11-30', new Map([['tipper', 980]]))
    const tipper = s.machines.find(m => m.machineId === 'tipper')!
    // Worked from the raw figures: the rounded 0.29 L/km would have read as 3.45.
    expect([tipper.kmPerLitre, tipper.meterRate]).toEqual([3.5, 0.29])
    expect(tipper.logbookKmPerLitre).toBeNull()
    const pc = s.machines.find(m => m.machineId === 'pc210')!
    expect([pc.meterRate, pc.kmPerLitre, pc.logbookKmPerLitre]).toEqual([12.5, null, null])
    // With no odometer readings, the logbook's km give it: 980 km on 130 L.
    const noReadings = runLedger([e('receipt', '2026-11-01', 500), e('issue', '2026-11-02', 70, { machineId: 'tipper' }), e('issue', '2026-11-06', 60, { machineId: 'tipper' })], fleet)
    const t2 = summarise(noReadings, fleet, '2026-11-01', '2026-11-30', new Map([['tipper', 980]])).machines.find(m => m.machineId === 'tipper')!
    expect([t2.kmPerLitre, t2.logbookKmPerLitre]).toEqual([null, 7.54])
  })

  it('puts two fills of one machine on the same day in meter order, whatever order they were typed in', () => {
    const withDg: MachineInput[] = [...machines, { id: 'dg', name: 'Mahindra Powerol DG set', ownership: 'owned', fuelType: 'diesel', meterUnit: 'hours' }]
    // The evening fill (meter 1212) was typed before the morning one (1200).
    const rows = runLedger([
      e('receipt', '2026-12-02', 600),
      e('issue', '2026-12-02', 40, { machineId: 'dg', meterReading: 1212 }),
      e('issue', '2026-12-02', 40, { machineId: 'dg', meterReading: 1200 }),
      e('issue', '2026-12-03', 40, { machineId: 'dg', meterReading: 1220 }),
    ], withDg)
    expect(rows.filter(r => r.machineId === 'dg').map(r => Number(r.entry.meterReading))).toEqual([1200, 1212, 1220])
    const s = summarise(rows, withDg, '2026-12-01', '2026-12-31')
    // 80 L burnt between 1200 and 1220 hours: 4 L an hour, and no "meter went backwards".
    expect(s.machines.find(m => m.machineId === 'dg')!.meterRate).toBe(4)
    expect(s.warnings.filter(w => w.kind === 'meter_backwards')).toEqual([])
  })

  it('reads the DG panel in hours and minutes, to the minute', () => {
    // The panel's "1094 hrs 48 min" is stored as 1094.8 hours.
    expect(meterText(1094.8, 'hours', true)).toBe('1,094 h 48 min')
    // Every minute survives the round trip through two decimal places.
    for (let m = 0; m < 60; m++) expect(meterText(Math.round((1094 + m / 60) * 100) / 100, 'hours', true)).toBe(`1,094 h ${m} min`)
    expect(meterText(41445, 'km')).toBe('41,445 km')
  })

  it("reads the excavators' hour meters in decimal hours, as they show it", () => {
    expect(meterText(7644.5, 'hours')).toBe('7,644.5 h')
    expect(meterText(7644, 'hours', false)).toBe('7,644 h')
  })

  it('goes by the name while a machine has no setting yet, and by the setting once it has one', () => {
    expect(readsMinutes({ meterUnit: 'hours', meterMinutes: null, name: 'Mahindra Powerol DG set' })).toBe(true)
    expect(readsMinutes({ meterUnit: 'hours', meterMinutes: null, name: 'Second one', kind: 'Generator' })).toBe(true)
    expect(readsMinutes({ meterUnit: 'hours', meterMinutes: null, name: 'Komatsu PC210 excavator' })).toBe(false)
    expect(readsMinutes({ meterUnit: 'hours', meterMinutes: false, name: 'DG set' })).toBe(false)
    expect(readsMinutes({ meterUnit: 'km', meterMinutes: true, name: 'DG tanker' })).toBe(false)
  })

  it('knows a generator by its name or type', () => {
    for (const name of ['Mahindra Powerol DG set', 'DG', 'D.G. set', 'Genset 62.5 kVA', 'Gen-set', 'Silent generator']) expect(GENERATOR.test(name)).toBe(true)
    for (const name of ['Komatsu PC210 excavator', 'JCB 3DX backhoe loader', 'Sany excavator', 'Bharat Benz Tipper', 'Road roller', 'Edge cutter']) expect(GENERATOR.test(name)).toBe(false)
  })

  it('carries how each hour meter reads to the machine totals and the meter warnings', () => {
    const two: MachineInput[] = [
      { id: 'dg', name: 'DG set', ownership: 'owned', fuelType: 'diesel', meterUnit: 'hours', meterMinutes: true },
      { id: 'pc', name: 'Komatsu', ownership: 'owned', fuelType: 'diesel', meterUnit: 'hours', meterMinutes: false },
      { id: 'tip', name: 'Tipper', ownership: 'hired', ownerName: 'X', fuelType: 'diesel', meterUnit: 'km', meterMinutes: true },
    ]
    const rows = runLedger([
      e('receipt', '2026-12-01', 600),
      e('issue', '2026-12-02', 30, { machineId: 'dg', meterReading: 1100 }),
      e('issue', '2026-12-03', 30, { machineId: 'dg', meterReading: 1090 }),
      e('issue', '2026-12-02', 40, { machineId: 'pc', meterReading: 7644.5 }),
      e('issue', '2026-12-03', 40, { machineId: 'tip', meterReading: 41445 }),
    ], two)
    const s = summarise(rows, two, '2026-12-01', '2026-12-31', new Map(), '2026-12-07')
    const by = (id: string) => s.machines.find(m => m.machineId === id)!
    expect(by('dg').meterMinutes).toBe(true)
    expect(by('pc').meterMinutes).toBe(false)
    // Hours and minutes means nothing on an odometer.
    expect(by('tip').meterMinutes).toBe(false)
    expect(s.warnings.find(w => w.kind === 'meter_backwards')).toMatchObject({ machineId: 'dg', meterMinutes: true })
  })

  it("measures the DG set's burn to the minute: 1094 h 48 min to 1102 h 21 min on 30 L", () => {
    const withDg: MachineInput[] = [...machines, { id: 'dg', name: 'Mahindra Powerol DG set', ownership: 'owned', fuelType: 'diesel', meterUnit: 'hours' }]
    const hm = (h: number, m: number) => Math.round((h + m / 60) * 100) / 100
    const rows = runLedger([
      e('receipt', '2026-12-01', 600),
      e('issue', '2026-12-04', 30, { machineId: 'dg', meterReading: hm(1094, 48) }),
      e('issue', '2026-12-05', 30, { machineId: 'dg', meterReading: hm(1102, 21) }),
    ], withDg)
    // 7 h 33 min is 7.55 h; 30 L over that is 3.97 L/hr. Minutes typed as decimals
    // (1094.48 to 1102.21) would have made it 7.73 h and 3.88 L/hr.
    expect(summarise(rows, withDg, '2026-12-01', '2026-12-31').machines.find(m => m.machineId === 'dg')!.meterRate).toBe(3.97)
  })

  it('works out litres per hour from meter readings at each fill', () => {
    const rows = runLedger([
      e('receipt', '2026-11-01', 1000),
      e('issue', '2026-11-02', 200, { machineId: 'pc210', meterReading: 6900 }),
      e('issue', '2026-11-04', 150, { machineId: 'pc210', meterReading: 6916 }),
      e('issue', '2026-11-06', 180, { machineId: 'pc210', meterReading: 6930 }),
    ], machines)
    const pc = summarise(rows, machines, '2026-11-01', '2026-11-30').machines.find(m => m.machineId === 'pc210')!
    // 200 + 150 litres burnt over 30 hours; the last fill is still in the tank.
    expect(pc.meterRate).toBe(11.67)
    expect(pc.lastMeter).toBe(6930)
  })

  it('falls back to logbook hours when fills have no meter readings, and says so', () => {
    const rows = runLedger(sheet(), machines)
    const s = summarise(rows, machines, '2026-11-01', '2026-11-30', new Map([['pc210', 32]]))
    const pc = s.machines.find(m => m.machineId === 'pc210')!
    expect(pc.meterRate).toBeNull()
    expect(pc.logbookRate).toBe(12.5)
    expect(s.warnings.filter(w => w.kind === 'no_meter')).toEqual([{ kind: 'no_meter', machines: [{ machineId: 'pc210', name: 'Komatsu PC210 excavator', fills: 2 }, { machineId: 'jcb', name: 'JCB 3DX backhoe loader', fills: 2 }, { machineId: 'sany', name: 'Sany excavator', fills: 1 }, { machineId: 'roller', name: 'Road roller', fills: 1 }] }])
  })

  it('warns when stock goes below zero, a meter goes backwards, or the logbook names a machine not on the list', () => {
    const rows = runLedger([
      e('receipt', '2026-11-01', 100),
      e('issue', '2026-11-02', 80, { machineId: 'jcb', meterReading: 500 }),
      e('issue', '2026-11-03', 40, { machineId: 'jcb', meterReading: 480 }),
      e('issue', '2026-11-03', 5, { logbookMachine: 'Tipper' }),
    ], machines)
    const kinds = summarise(rows, machines, '2026-11-01', '2026-11-30').warnings
    expect(kinds).toContainEqual({ kind: 'negative_stock', fuelType: 'diesel', date: '2026-11-03', balance: -20 })
    expect(kinds).toContainEqual(expect.objectContaining({ kind: 'meter_backwards', machineId: 'jcb', reading: 480, previous: 500 }))
    expect(kinds).toContainEqual({ kind: 'unlisted_machine', logbookMachine: 'Tipper', litres: 5 })
  })

  it('isolates diesel and petrol warnings per register without dropping either fuel', () => {
    const mixed: MachineInput[] = [
      ...machines,
      { id: 'cutter', name: 'Honda concrete cutter', ownership: 'owned', fuelType: 'petrol', meterUnit: 'hours' },
    ]
    const rows = runLedger([
      e('receipt', '2026-11-01', 100),
      e('issue', '2026-11-02', 50, { machineId: 'jcb' }),
      e('receipt', '2026-11-01', 10, { fuelType: 'petrol' }),
      e('issue', '2026-11-02', 15, { fuelType: 'petrol', machineId: 'cutter', meterReading: 20 }),
      e('issue', '2026-11-03', 5, { fuelType: 'petrol', machineId: 'cutter', meterReading: 15 }),
    ], mixed)
    const s = summarise(rows, mixed, '2026-11-01', '2026-11-30')
    const dieselWarnings = warningsForFuel(s.warnings, mixed, 'diesel')
    const petrolWarnings = warningsForFuel(s.warnings, mixed, 'petrol')
    expect(dieselWarnings.map(w => w.kind)).toContain('unpriced_receipts')
    expect(dieselWarnings.some(w => w.kind === 'negative_stock' && w.fuelType === 'petrol')).toBe(false)
    expect(dieselWarnings.some(w => w.kind === 'meter_backwards')).toBe(false)
    expect(petrolWarnings).toContainEqual({ kind: 'negative_stock', fuelType: 'petrol', date: '2026-11-02', balance: -5 })
    expect(petrolWarnings).toContainEqual(expect.objectContaining({ kind: 'meter_backwards', machineId: 'cutter' }))
    expect(petrolWarnings.some(w => w.kind === 'no_meter')).toBe(false)
  })
})
