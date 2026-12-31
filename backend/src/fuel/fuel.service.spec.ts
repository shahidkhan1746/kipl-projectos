import { BadRequestException, ForbiddenException } from '@nestjs/common'
import { FindOperator } from 'typeorm'
import { FuelService, REPORT_LINK_TTL_SECONDS, siteToday } from './fuel.service'
import { StorageService } from '../storage/storage.service'
import { FuelEntry, FuelMachine } from './fuel.entity'
import { FleetLog } from '../fleet/fleet-log.entity'
import { plainToInstance } from 'class-transformer'
import { validate } from 'class-validator'
import { FuelPaymentDto } from './fuel.dto'

/** Enough of a TypeORM repository to run the service against rows in memory. */
function memoryRepo<T extends { id?: string }>(rows: T[]) {
  let seq = 0
  const matches = (row: any, where: any = {}) => Object.entries(where).every(([k, v]) => {
    if (v instanceof FindOperator) {
      const op = v as FindOperator<any>
      if (op.type === 'isNull') return row[k] === null || row[k] === undefined
      if (op.type === 'not') return !matches(row, { [k]: op.value })
      if (op.type === 'between') return row[k] >= op.value[0] && row[k] <= op.value[1]
      throw new Error(`unsupported operator ${op.type}`)
    }
    return row[k] === v
  })
  return {
    rows,
    find: jest.fn(async (o: any = {}) => rows.filter(r => matches(r, o.where))),
    findOne: jest.fn(async (o: any = {}) => {
      const found = rows.filter(r => matches(r, o.where))
      if (o.order?.date) found.sort((a: any, b: any) => a.date.localeCompare(b.date))
      return found[0] ?? null
    }),
    create: jest.fn((d: any) => ({ ...d })),
    update: jest.fn(async (where: any, patch: any) => {
      const hit = rows.filter(r => matches(r, where))
      for (const r of hit) Object.assign(r, patch)
      return { affected: hit.length }
    }),
    save: jest.fn(async (d: any) => {
      if (!d.id) { d.id = `id${++seq}`; d.createdAt = new Date(2026, 10, 1, 0, 0, seq); rows.push(d) }
      return d
    }),
    query: jest.fn(async () => [{ '?column?': 1 }]),
  }
}

const PROJECT = '4a5176c7-0f53-42cc-bbd8-1a7259648a96'
const user = { id: 'u1', name: 'Site Engineer' } as any

function setup(opts: { pump?: boolean; dataSource?: any; storage?: any } = {}) {
  const machines = memoryRepo<Partial<FuelMachine>>([
    { id: 'pc210', projectId: PROJECT, name: 'Komatsu PC210 excavator', ownership: 'owned', operator: 'Rinku', fuelType: 'diesel', meterUnit: 'hours', logbookNames: 'PC210, Poclain', active: true },
    { id: 'sany', projectId: PROJECT, name: 'Sany excavator', ownership: 'hired', ownerName: 'Wani Infra', fuelType: 'diesel', meterUnit: 'hours', logbookNames: 'Sany', active: true },
    { id: 'old', projectId: PROJECT, name: 'Old tipper', ownership: 'owned', fuelType: 'diesel', meterUnit: 'km', active: false },
  ])
  const entries = memoryRepo<Partial<FuelEntry>>([
    { id: 'open', projectId: PROJECT, entryType: 'adjustment', fuelType: 'diesel', date: '2026-11-20', litres: 20, voidedAt: null, createdAt: new Date(2026, 10, 1) },
  ])
  const projects = { allowedProjectIds: jest.fn(async () => null), findById: jest.fn(async () => ({})) }
  const suppliers = memoryRepo<any>(opts.pump
    ? [{ id: 'hfs', projectId: PROJECT, name: 'Hazratbal Filling Station', rate: '96.42', isDefault: true, active: true },
       { id: 'iocl', projectId: PROJECT, name: 'IOCL Nishat', rate: '95.10', isDefault: false, active: true }]
    : [])
  const payments = memoryRepo<any>([])
  // The register sums logbook hours with a query builder; an empty logbook here.
  const logbook: any = memoryRepo<any>([])
  const qb: any = { select: () => qb, addSelect: () => qb, where: () => qb, groupBy: () => qb, getRawMany: async () => [] }
  logbook.createQueryBuilder = () => qb
  const service = new FuelService(entries as any, machines as any, logbook, projects as any, suppliers as any, payments as any, opts.dataSource, opts.storage)
  return { service, entries, machines, projects, suppliers, payments }
}

const issue = (over: any = {}) => ({ projectId: PROJECT, entryType: 'issue', date: '2026-11-22', litres: 50, machineId: 'pc210', ...over } as any)

describe('FuelService entries', () => {
  it('records an issue against the machine, with its regular operator unless someone else took it', async () => {
    const { service } = setup()
    const { entry } = await service.createEntry(issue({ meterReading: 6935.2 }), user)
    expect(entry).toMatchObject({ entryType: 'issue', machineId: 'pc210', operator: 'Rinku', meterReading: 6935.2, recordedByName: 'Site Engineer', fuelType: 'diesel' })
    const other = await service.createEntry(issue({ operator: ' Relief operator ' }), user)
    expect(other.entry.operator).toBe('Relief operator')
  })

  it('refuses an issue with no machine, to a machine no longer on site, or to another project\'s machine', async () => {
    const { service } = setup()
    await expect(service.createEntry(issue({ machineId: undefined }), user)).rejects.toThrow('Choose the machine')
    await expect(service.createEntry(issue({ machineId: 'old' }), user)).rejects.toThrow('no longer on site')
    await expect(service.createEntry(issue({ projectId: '00000000-0000-4000-8000-000000000000' }), user)).rejects.toThrow('Choose the machine')
  })

  it('works out the bill total from the rate, or the rate from the total', async () => {
    const { service } = setup()
    const a = await service.createEntry({ projectId: PROJECT, entryType: 'receipt', date: '2026-11-20', litres: 400, rate: 92.5, machineId: 'pc210' } as any, user)
    expect(a.entry).toMatchObject({ amount: 37000, rate: 92.5, machineId: null })
    const b = await service.createEntry({ projectId: PROJECT, entryType: 'receipt', date: '2026-11-22', litres: 600, amount: 55500 } as any, user)
    expect(b.entry.rate).toBe(92.5)
  })

  it('needs a reason for a stock adjustment, and allows it to be negative', async () => {
    const { service } = setup()
    await expect(service.createEntry({ projectId: PROJECT, entryType: 'adjustment', date: '2026-11-22', litres: -12 } as any, user)).rejects.toThrow('Say why')
    const { entry } = await service.createEntry({ projectId: PROJECT, entryType: 'adjustment', date: '2026-11-22', litres: -12, remarks: 'Dip check' } as any, user)
    expect(entry.litres).toBe(-12)
  })

  it('refuses future dates and nonsense quantities', async () => {
    const { service } = setup()
    await expect(service.createEntry(issue({ date: '2999-01-01' }), user)).rejects.toThrow('future')
    await expect(service.createEntry(issue({ litres: 0 }), user)).rejects.toThrow(BadRequestException)
    await expect(service.createEntry(issue({ litres: -5 }), user)).rejects.toThrow(BadRequestException)
  })

  it('saves but warns when stock goes below zero, a fill looks entered twice, or the meter goes backwards', async () => {
    const { service } = setup()
    await service.createEntry(issue({ litres: 10, meterReading: 7000 }), user)
    // The next day, a lower reading than the day before.
    const back = await service.createEntry(issue({ litres: 5, date: '2026-11-23', meterReading: 6990 }), user)
    expect(back.warnings.map(w => w.kind)).toEqual(['meter_backwards'])
    // The same fill, at the same reading, entered again.
    const again = await service.createEntry(issue({ litres: 10, meterReading: 7000 }), user)
    expect(again.warnings.map(w => w.kind)).toContain('possible_duplicate')
    const { service: other } = setup()
    const more = await other.createEntry(issue({ litres: 70, date: '2026-11-23' }), user)
    expect(more.warnings[0]).toMatchObject({ kind: 'negative_stock' })
    expect(more.warnings[0].message).toContain('-50 L')
  })

  it('voids rather than deletes, and will not edit a voided entry', async () => {
    const { service } = setup()
    const { entry } = await service.createEntry(issue(), user)
    const voided = await service.voidEntry(entry.id, { projectId: PROJECT, reason: 'Entered twice' }, user)
    expect(voided).toMatchObject({ voidReason: 'Entered twice', voidedByName: 'Site Engineer' })
    await expect(service.updateEntry(entry.id, issue(), user)).rejects.toThrow('voided')
  })

  it('checks the project for every call', async () => {
    const { service, projects } = setup()
    projects.allowedProjectIds.mockResolvedValueOnce(['another-project'] as any)
    await expect(service.register({ projectId: PROJECT }, user)).rejects.toThrow('Not assigned')
  })
})

describe('FuelService two entries in a day', () => {
  const receipt = (over: any = {}) => ({ projectId: PROJECT, entryType: 'receipt', date: '2026-12-02', litres: 600, ...over } as any)

  it('takes two fills of the generator in a day as two fills when their meter readings differ', async () => {
    const { service } = setup()
    await service.createEntry(receipt({ date: '2026-12-01', billNo: '4800' }), user)
    await service.createEntry(issue({ date: '2026-12-02', litres: 40, meterReading: 1200 }), user)
    const second = await service.createEntry(issue({ date: '2026-12-02', litres: 40, meterReading: 1212 }), user)
    expect(second.warnings).toEqual([])
    // Typed in the wrong order: still not a meter going backwards.
    const { service: s2 } = setup()
    await s2.createEntry(receipt({ date: '2026-12-01', billNo: '4800' }), user)
    await s2.createEntry(issue({ date: '2026-12-02', litres: 40, meterReading: 1212 }), user)
    expect((await s2.createEntry(issue({ date: '2026-12-02', litres: 40, meterReading: 1200 }), user)).warnings).toEqual([])
  })

  it('still asks about a same-size fill with no reading, or the same reading', async () => {
    const { service } = setup()
    await service.createEntry(receipt({ date: '2026-12-01', billNo: '4800' }), user)
    await service.createEntry(issue({ date: '2026-12-02', litres: 40, meterReading: 1200 }), user)
    const again = await service.createEntry(issue({ date: '2026-12-02', litres: 40, meterReading: 1200 }), user)
    expect(again.warnings.map(w => w.kind)).toContain('possible_duplicate')
    const noReading = await service.createEntry(issue({ date: '2026-12-02', litres: 40 }), user)
    expect(noReading.warnings.find(w => w.kind === 'possible_duplicate')!.message).toContain('record the meter at each')
  })

  it('takes two 600 L purchases in a day with their own bill numbers, and flags the same one entered twice', async () => {
    const { service } = setup()
    expect((await service.createEntry(receipt({ billNo: '4801' }), user)).warnings).toEqual([])
    expect((await service.createEntry(receipt({ billNo: '4802' }), user)).warnings).toEqual([])
    const sameBill = await service.createEntry(receipt({ date: '2026-12-01', litres: 500, billNo: ' 4801 ' }), user)
    expect(sameBill.warnings.map(w => w.message)).toEqual(['Bill 4801 is already entered, on 2026-12-02. If it is the same purchase, void one of them.'])
    const noBill = await service.createEntry(receipt({}), user)
    expect(noBill.warnings.find(w => w.kind === 'possible_duplicate')!.message).toBe('A purchase of 600 L on 2026-12-02 is already recorded. If this is a second load, nothing to do. If it is the same purchase entered twice, void one of them.')
  })

  it('flags two same-size purchases in a day when neither has a bill number', async () => {
    const { service } = setup()
    expect((await service.createEntry(receipt({}), user)).warnings).toEqual([])
    const second = await service.createEntry(receipt({}), user)
    expect(second.warnings.map(w => w.kind)).toEqual(['possible_duplicate'])
  })

  it('compares bill numbers only within one supplier, and keeps their slashes', async () => {
    const { service } = setup()
    await service.createEntry(receipt({ supplier: 'Hazratbal Filling Station', billNo: '4801' }), user)
    // Another pump's own bill 4801 is a different purchase.
    expect((await service.createEntry(receipt({ date: '2026-12-01', supplier: 'IOCL Nishat', billNo: '4801' }), user)).warnings).toEqual([])
    await service.createEntry(receipt({ date: '2026-11-30', supplier: 'Hazratbal Filling Station', litres: 300, billNo: '1/23' }), user)
    expect((await service.createEntry(receipt({ date: '2026-11-29', supplier: 'Hazratbal Filling Station', litres: 200, billNo: '12/3' }), user)).warnings).toEqual([])
    const repeat = await service.createEntry(receipt({ date: '2026-11-28', supplier: 'Hazratbal Filling Station', litres: 100, billNo: ' 1/23 ' }), user)
    expect(repeat.warnings.map(w => w.message)).toEqual(['Bill 1/23 is already entered, on 2026-11-30. If it is the same purchase, void one of them.'])
  })
})

describe('FuelService staff vehicles', () => {
  const car = (over: any = {}) => ({ projectId: PROJECT, name: "Rinku's car", kind: 'Car', ownership: 'staff', ownerName: 'Rinku', operator: 'Rinku', fuelType: 'diesel', meterUnit: 'km', assetId: 'a55e7000-0000-4000-8000-000000000008', ...over } as any)

  it('keeps the staff member a vehicle belongs to, and never links it to a company asset', async () => {
    const { service } = setup()
    const saved = await service.createMachine(car(), user)
    expect(saved).toMatchObject({ ownership: 'staff', ownerName: 'Rinku', assetId: null })
  })

  it('keeps odometer readings to one decimal place, and hour meters to the minute', async () => {
    const { service } = setup()
    const tipper = await service.createMachine({ projectId: PROJECT, name: 'Tipper', ownership: 'owned', fuelType: 'diesel', meterUnit: 'km' } as any, user)
    await expect(service.createEntry({ projectId: PROJECT, entryType: 'issue', date: '2026-11-22', litres: 5, machineId: tipper.id, meterReading: 41445.25 } as any, user)).rejects.toThrow('at most one decimal place')
    expect((await service.createEntry({ projectId: PROJECT, entryType: 'issue', date: '2026-11-22', litres: 5, machineId: tipper.id, meterReading: 41445.2 } as any, user)).entry.meterReading).toBe(41445.2)
    // 1094 h 47 min is 1094.78 hours: two places, allowed on an hour meter.
    expect((await service.createEntry(issue({ litres: 5, meterReading: 1094.78 }), user)).entry.meterReading).toBe(1094.78)
  })

  it('takes diesel to a staff vehicle without a meter reading', async () => {
    const { service } = setup()
    const saved = await service.createMachine(car(), user)
    const { entry, warnings } = await service.createEntry({ projectId: PROJECT, entryType: 'issue', date: '2026-11-22', litres: 10, machineId: saved.id } as any, user)
    expect(entry).toMatchObject({ machineId: saved.id, operator: 'Rinku', meterReading: null, litres: 10 })
    expect(warnings.filter(w => w.kind === 'meter_backwards')).toEqual([])
  })
})

describe('FuelService hour meters: the DG in hours and minutes, the rest decimal', () => {
  const machine = (over: any) => ({ projectId: PROJECT, ownership: 'owned', fuelType: 'diesel', meterUnit: 'hours', ...over } as any)

  it('reads a new DG set in hours and minutes, and a new excavator in decimal hours, from the name', async () => {
    const { service } = setup()
    expect((await service.createMachine(machine({ name: 'Mahindra Powerol DG set' }), user)).meterMinutes).toBe(true)
    expect((await service.createMachine(machine({ name: 'Second one', kind: 'Generator' }), user)).meterMinutes).toBe(true)
    expect((await service.createMachine(machine({ name: 'Tata Hitachi excavator' }), user)).meterMinutes).toBe(false)
    // Hours and minutes means nothing on an odometer, even if asked for.
    expect((await service.createMachine(machine({ name: 'Tipper 2', meterUnit: 'km', meterMinutes: true }), user)).meterMinutes).toBe(false)
  })

  it('keeps the setting chosen by hand, and keeps it when an older screen leaves it out', async () => {
    const { service, machines } = setup()
    const dg = await service.createMachine(machine({ name: 'DG set' }), user)
    expect((await service.updateMachine(dg.id!, machine({ name: 'DG set', meterMinutes: false }), user)).meterMinutes).toBe(false)
    expect((await service.updateMachine(dg.id!, machine({ name: 'DG set', operator: 'Yasir' }), user)).meterMinutes).toBe(false)
    expect((await service.updateMachine('pc210', machine({ name: 'Komatsu PC210 excavator', meterMinutes: true }), user)).meterMinutes).toBe(true)
    // An older screen's save leaves the setting out of what is written, so a
    // choice another manager made meanwhile is not overwritten.
    const data = await (service as any).machineData(machine({ name: 'DG set', operator: 'Rinku' }), dg.id)
    expect(data.operator).toBe('Rinku')
    expect('meterMinutes' in data).toBe(false)
    // Moving to the odometer always clears it.
    expect((await (service as any).machineData(machine({ name: 'DG set', meterUnit: 'km' }), dg.id)).meterMinutes).toBe(false)
    expect(machines.rows.find(m => m.id === dg.id)?.meterMinutes).toBe(false)
  })

  it('reads a DG set with no setting yet (added during the deploy) in hours and minutes', async () => {
    const { service, machines } = setup()
    machines.rows.push({ id: 'dg', projectId: PROJECT, name: 'Mahindra Powerol DG set', kind: 'DG set', ownership: 'owned', fuelType: 'diesel', meterUnit: 'hours', meterMinutes: null, active: true })
    const reg = await service.register({ projectId: PROJECT, from: '2026-11-01', to: '2026-11-30' } as any, user)
    expect(reg.machines.find(m => m.id === 'dg')?.meterMinutes).toBe(true)
    expect(reg.machines.find(m => m.id === 'pc210')?.meterMinutes).toBe(false)
  })

  it('lists every machine with a yes or no, and words a backwards excavator meter in decimal hours', async () => {
    const { service } = setup()
    await service.createEntry({ projectId: PROJECT, entryType: 'receipt', date: '2026-11-21', litres: 400 } as any, user)
    await service.createEntry(issue({ date: '2026-11-21', meterReading: 7644.5 }), user)
    const { warnings } = await service.createEntry(issue({ date: '2026-11-22', litres: 40, meterReading: 7640 }), user)
    expect(warnings.find(w => w.kind === 'meter_backwards')?.message).toContain('7,640 h is lower than the last one, 7,644.5 h')
    const reg = await service.register({ projectId: PROJECT, from: '2026-11-01', to: '2026-11-30' } as any, user)
    expect(reg.machines.map(m => m.meterMinutes)).toEqual([false, false, false])
  })
})

describe('FuelService pump account', () => {
  const receipt = (over: any = {}) => ({ projectId: PROJECT, entryType: 'receipt', date: '2026-11-25', litres: 600, ...over } as any)
  const payment = (over: any = {}) => ({ projectId: PROJECT, date: '2026-11-25', amount: 500000, mode: 'NEFT', reference: '814629437', ...over } as any)

  it('keeps the bank receipt with a payment, and shows it on the pump ledger', async () => {
    const { service } = setup({ pump: true })
    const url = 'https://res.cloudinary.com/kipl/image/upload/fuel-payments/neft-815394703.webp'
    const { entry } = await service.createPayment(payment({ date: '2026-12-09', amount: 1000000, reference: '815394703', receiptUrl: url }), user)
    expect(entry).toMatchObject({ amount: 1000000, reference: '815394703', receiptUrl: url })
    const reg = await service.register({ projectId: PROJECT, from: '2026-12-01', to: '2026-12-09' } as any, user)
    expect(reg.pump!.lines.find(l => l.id === entry.id)).toMatchObject({ kind: 'payment', receiptUrl: url })
  })

  it('attaches a receipt to a payment recorded without one, but not to a voided payment or a lift', async () => {
    const { service, payments } = setup({ pump: true })
    const { entry } = await service.createPayment(payment(), user)
    expect(entry.receiptUrl ?? null).toBeNull()
    const url = 'https://storage.example.com/fuel-payments/814629437.pdf'
    expect(await service.attachReceipt(entry.id, { projectId: PROJECT, receiptUrl: url }, user)).toMatchObject({ id: entry.id, receiptUrl: url })
    await service.voidPayment(entry.id, { projectId: PROJECT, reason: 'Entered twice' } as any, user)
    await expect(service.attachReceipt(entry.id, { projectId: PROJECT, receiptUrl: url }, user)).rejects.toThrow('voided')
    payments.rows.push({ id: 'lift1', projectId: PROJECT, supplierId: 'hfs', entryType: 'lift', date: '2026-11-04', amount: 19284, voidedAt: null })
    await expect(service.attachReceipt('lift1', { projectId: PROJECT, receiptUrl: url }, user)).rejects.toThrow('Payment not found')
  })

  it('saves a payment once when the same form is sent twice (its reply lost on the way back)', async () => {
    const { service, payments } = setup({ pump: true })
    const first = await service.createPayment(payment({ requestKey: 'pay-6f1c2a9e-01' }), user)
    const again = await service.createPayment(payment({ requestKey: 'pay-6f1c2a9e-01' }), user)
    expect(again.entry.id).toBe(first.entry.id)
    expect(again.warnings).toEqual([])
    expect(payments.rows.filter(r => r.entryType === 'payment')).toHaveLength(1)
    // A new form is a new payment, flagged as a possible duplicate as before.
    const other = await service.createPayment(payment({ requestKey: 'pay-6f1c2a9e-02' }), user)
    expect(other.entry.id).not.toBe(first.entry.id)
    expect(other.warnings[0].kind).toBe('possible_duplicate')
  })

  it('takes only a web address as a receipt, so a link can never run script', async () => {
    const errors = async (receiptUrl: string) =>
      (await validate(plainToInstance(FuelPaymentDto, { projectId: PROJECT, date: '2026-12-09', amount: 1000, receiptUrl }))).map(e => e.property)
    expect(await errors('javascript:alert(1)')).toContain('receiptUrl')
    expect(await errors('data:text/html;base64,PHNjcmlwdD4=')).toContain('receiptUrl')
    expect(await errors('https://res.cloudinary.com/kipl/raw/upload/fuel-payments/a.pdf')).not.toContain('receiptUrl')
  })

  it('takes a purchase with no supplier from the default pump, at its current price', async () => {
    const { service } = setup({ pump: true })
    const { entry } = await service.createEntry(receipt({ billNo: '4782' }), user)
    expect(entry).toMatchObject({ supplierId: 'hfs', supplier: 'Hazratbal Filling Station', rate: 96.42, amount: 57852, billNo: '4782' })
  })

  it('keeps a bill rate given, matches a supplier by name, and leaves an unlisted one off every advance', async () => {
    const { service } = setup({ pump: true })
    expect((await service.createEntry(receipt({ rate: 97 }), user)).entry).toMatchObject({ supplierId: 'hfs', rate: 97, amount: 58200 })
    expect((await service.createEntry(receipt({ supplier: 'iocl  nishat' }), user)).entry).toMatchObject({ supplierId: 'iocl', supplier: 'IOCL Nishat', rate: 95.1 })
    expect((await service.createEntry(receipt({ supplier: 'Roadside drum seller' }), user)).entry).toMatchObject({ supplierId: null, supplier: 'Roadside drum seller', rate: null, amount: null })
    await expect(service.createEntry(receipt({ supplierId: '00000000-0000-4000-8000-000000000000' }), user)).rejects.toThrow('not on this project')
  })

  it('records a payment to the pump and warns when the same one is entered twice', async () => {
    const { service } = setup({ pump: true })
    const first = await service.createPayment(payment(), user)
    expect(first.entry).toMatchObject({ supplierId: 'hfs', entryType: 'payment', amount: 500000, mode: 'NEFT', reference: '814629437', recordedByName: 'Site Engineer' })
    expect(first.warnings).toEqual([])
    const again = await service.createPayment(payment({ date: '2026-11-24' }), user)
    expect(again.warnings[0].message).toContain('Rs 5,00,000 on 2026-11-25 (ref 814629437) is already recorded')
    await expect(service.createPayment(payment({ date: '2099-01-01' }), user)).rejects.toThrow('future')
  })

  it('shows the advance in the register: paid, taken through purchases, and left', async () => {
    const { service } = setup({ pump: true })
    await service.createPayment(payment({ amount: 100000, reference: null }), user)
    await service.createEntry(receipt({ litres: 600 }), user)
    const { pump, suppliers } = await service.register({ projectId: PROJECT, from: '2026-11-01', to: '2026-11-25' }, user)
    expect(suppliers.map(x => x.name)).toEqual(['Hazratbal Filling Station', 'IOCL Nishat'])
    expect(pump).toMatchObject({ paid: 100000, taken: 57852, balance: 42148, balanceLitres: 437 })
    expect(pump!.lines.map(l => [l.kind, l.balance])).toEqual([['payment', 100000], ['purchase', 42148]])
  })

  it('voids a payment rather than deleting it, and the advance drops', async () => {
    const { service } = setup({ pump: true })
    const { entry } = await service.createPayment(payment(), user)
    await service.voidPayment(entry.id, { projectId: PROJECT, reason: 'Entered twice' }, user)
    const { pump } = await service.register({ projectId: PROJECT, to: '2026-11-25' }, user)
    expect(pump!.paid).toBe(0)
    await expect(service.voidPayment(entry.id, { projectId: PROJECT, reason: 'again' }, user)).rejects.toThrow('already voided')
  })

  it('has no pump account until a default supplier is listed, and refuses payments to nobody', async () => {
    const { service } = setup()
    expect((await service.register({ projectId: PROJECT, to: '2026-11-25' }, user)).pump).toBeNull()
    await expect(service.createPayment(payment(), user)).rejects.toThrow('no filling station')
  })

  it('keeps one default supplier and its price editable', async () => {
    const { service, suppliers } = setup({ pump: true })
    await service.saveSupplier('hfs', { projectId: PROJECT, name: 'Hazratbal Filling Station', rate: 97.5 }, user)
    expect(suppliers.rows.find(x => x.id === 'hfs')).toMatchObject({ rate: 97.5, isDefault: true })
    await service.saveSupplier('iocl', { projectId: PROJECT, name: 'IOCL Nishat', rate: 95.1, isDefault: true }, user)
    expect(suppliers.rows.filter(x => x.isDefault).map(x => x.id)).toEqual(['iocl'])
    await expect(service.saveSupplier(null, { projectId: PROJECT, name: 'hazratbal filling station' }, user)).rejects.toThrow('already on the list')
  })
})

describe('FuelService and the Fleet logbook', () => {
  const log = (over: Partial<FleetLog> = {}) => ({ id: 'log1', projectId: PROJECT, logType: 'plant', date: '2026-11-22', machineId: 'poclain', operator: 'Rinku', hourStart: '6935.2', fuelLitres: '60', reportedBy: 'Supervisor', ...over } as any as FleetLog)

  it('turns diesel typed into a logbook entry into an issue for the matched machine', async () => {
    const { service, entries } = setup()
    await service.syncFromFleetLog(log())
    const made = entries.rows.find(r => r.fleetLogId === 'log1')!
    expect(made).toMatchObject({ entryType: 'issue', machineId: 'pc210', litres: 60, meterReading: 6935.2, logbookMachine: 'poclain', recordedByName: 'Supervisor' })
  })

  it('keeps the one issue in step when the logbook entry changes, and voids it when the diesel is taken off', async () => {
    const { service, entries } = setup()
    await service.syncFromFleetLog(log())
    await service.syncFromFleetLog(log({ fuelLitres: 80 as any }))
    expect(entries.rows.filter(r => r.fleetLogId === 'log1')).toHaveLength(1)
    expect(entries.rows.find(r => r.fleetLogId === 'log1')!.litres).toBe(80)
    await service.syncFromFleetLog(log({ fuelLitres: 0 as any }))
    expect(entries.rows.find(r => r.fleetLogId === 'log1')!.voidedAt).toBeInstanceOf(Date)
  })

  it('does not bring back an issue someone voided in the register', async () => {
    const { service, entries } = setup()
    await service.syncFromFleetLog(log())
    entries.rows.find(r => r.fleetLogId === 'log1')!.voidedAt = new Date()
    await service.syncFromFleetLog(log({ fuelLitres: 90 as any }))
    expect(entries.rows.filter(r => r.fleetLogId === 'log1' && !r.voidedAt)).toHaveLength(0)
  })

  it('ignores logbook entries from before the register started, and keeps an unlisted machine by its logbook name', async () => {
    const { service, entries } = setup()
    expect(await service.syncFromFleetLog(log({ date: '2026-11-10' }))).toBeNull()
    await service.syncFromFleetLog(log({ id: 'log2', machineId: 'Tipper 7' }))
    expect(entries.rows.find(r => r.fleetLogId === 'log2')).toMatchObject({ machineId: null, logbookMachine: 'Tipper 7' })
  })

  it('voids the issue when its logbook entry is deleted', async () => {
    const { service, entries } = setup()
    await service.syncFromFleetLog(log())
    await service.voidForFleetLog('log1')
    expect(entries.rows.find(r => r.fleetLogId === 'log1')!.voidReason).toBe('The Fleet logbook entry was deleted')
  })
})

describe('siteToday', () => {
  it('is the date in Srinagar, not on the UTC server', () => {
    expect(siteToday(new Date('2026-11-22T20:00:00Z'))).toBe('2026-11-23')
  })
})

describe('FuelService petrol isolation and monthly report signOff', () => {
  it('keeps petrol receipts off the diesel default pump advance and diesel rate', async () => {
    const { service } = setup({ pump: true })
    const saved = await service.createEntry(
      { projectId: PROJECT, entryType: 'receipt', fuelType: 'petrol', date: '2026-11-22', litres: 20, supplier: 'Nishat Auto' },
      user,
    )
    expect(saved.entry).toMatchObject({ fuelType: 'petrol', supplierId: null, supplier: 'Nishat Auto', rate: null, amount: null })
    const noSupplier = await service.createEntry(
      { projectId: PROJECT, entryType: 'receipt', fuelType: 'petrol', date: '2026-11-22', litres: 10 },
      user,
    )
    expect(noSupplier.entry).toMatchObject({ fuelType: 'petrol', supplierId: null, supplier: null, rate: null })
  })

  it('uses each fuel type’s own register start date when syncing from the Fleet logbook', async () => {
    const { service, machines, entries } = setup()
    machines.rows.push({
      id: 'bike1', projectId: PROJECT, name: 'Site Bike', ownership: 'staff', ownerName: 'Bilal',
      fuelType: 'petrol', meterUnit: 'km', logbookNames: 'Site Bike', active: true,
    })
    // Petrol register has no entries yet: pre-register logbook bike fill is skipped even though diesel started 20 Nov.
    expect(await service.syncFromFleetLog({
      id: 'plog1', projectId: PROJECT, logType: 'vehicle', date: '2026-11-25', vehicle: 'Site Bike', fuelLitres: '5',
    } as any)).toBeNull()
    // Once petrol register opens on 2026-12-01, later logbook bike fills sync cleanly as petrol.
    await service.createEntry({ projectId: PROJECT, entryType: 'adjustment', fuelType: 'petrol', date: '2026-12-01', litres: 20, remarks: 'Opening petrol stock' }, user)
    await service.syncFromFleetLog({
      id: 'plog2', projectId: PROJECT, logType: 'vehicle', date: '2026-12-02', vehicle: 'Site Bike', fuelLitres: '5',
    } as any)
    expect(entries.rows.find(r => r.fleetLogId === 'plog2')).toMatchObject({ fuelType: 'petrol', machineId: 'bike1', litres: 5 })
  })

  it('includes preparedBy, projectManager, and drops diesel pump from petrol reports', async () => {
    const { service, projects } = setup({ pump: true })
    projects.findById.mockResolvedValue({
      id: PROJECT,
      manager: { name: 'Gowhar Shah', designation: 'Project Manager' },
    })
    const dieselRes = await service.report(
      { projectId: PROJECT, month: '2026-11', fuel: 'diesel' },
      { id: 'u1', name: 'Zubair Ahmad Shah', role: 'engineer' } as any,
    )
    expect(dieselRes.fuel).toBe('diesel')
    expect(dieselRes.pump?.supplier).toBe('Hazratbal Filling Station')
    expect(dieselRes.signOff).toEqual({
      preparedBy: { name: 'Zubair Ahmad Shah', title: 'Site Engineer' },
      projectManager: { name: 'Gowhar Shah', title: 'Project Manager' },
    })

    const petrolRes = await service.report(
      { projectId: PROJECT, month: '2026-11', fuel: 'petrol' },
      { id: 'u2', name: 'Site Accountant', role: 'accountant' } as any,
    )
    expect(petrolRes.fuel).toBe('petrol')
    expect(petrolRes.pump).toBeNull()
    expect(petrolRes.signOff).toEqual({
      preparedBy: { name: 'Site Accountant', title: 'Accountant' },
      projectManager: { name: 'Gowhar Shah', title: 'Project Manager' },
    })
  })
})

describe('FuelService report download link', () => {
  const READERS = ['engineer', 'supervisor', 'project_manager', 'accounts'] as any
  const engineer = () => ({ id: 'u1', name: 'Zubair Ahmad Shah', role: 'engineer', isActive: true }) as any

  function linked(people: any[] = [engineer()]) {
    const config = { get: (k: string) => ({ JWT_SECRET: 'a-test-secret-for-download-links', PUBLIC_URL: 'https://api.example.test' } as Record<string, string>)[k] }
    const storage = new StorageService({} as any, config as any)
    const dataSource = {
      getRepository: () => ({ findOne: async ({ where }: any) => people.find(p => p.id === where.id) ?? null }),
      query: async () => [],
    }
    return { ...setup({ pump: true, dataSource, storage }), people }
  }
  /** The link's query, as the browser sends it back. */
  const queryOf = (url: string) => Object.fromEntries(new URL(url).searchParams) as any

  it('gives a ten-minute link to the month as a PDF, for the report it names and the user it was made for', async () => {
    const { service } = linked()
    const before = Math.floor(Date.now() / 1000)
    const link = await service.reportLink({ projectId: PROJECT, month: '2026-11' }, engineer())
    expect(link.fileName).toBe('KIPL-diesel-report-2026-11.pdf')
    expect(link.url.startsWith('https://api.example.test/api/v1/fuel/report/file?')).toBe(true)
    // The path, for the app to join to the API address it already reaches.
    expect(link.url).toBe(`https://api.example.test/api/v1/${link.path}`)
    const q = queryOf(link.url)
    expect(q).toMatchObject({ projectId: PROJECT, month: '2026-11', fuel: 'diesel', uid: 'u1' })
    expect(Number(q.exp) - before).toBeGreaterThanOrEqual(REPORT_LINK_TTL_SECONDS)
    expect(Number(q.exp) - before).toBeLessThanOrEqual(REPORT_LINK_TTL_SECONDS + 2)
    expect(q.sig).toMatch(/^[0-9a-f]{32}$/)
  })

  it('refuses a month not yet begun, and a project the user is not on, before giving a link', async () => {
    const { service, projects } = linked()
    await expect(service.reportLink({ projectId: PROJECT, month: `${Number(siteToday().slice(0, 4)) + 1}-01` }, engineer()))
      .rejects.toBeInstanceOf(BadRequestException)
    projects.allowedProjectIds.mockResolvedValueOnce(['another-project'] as any)
    await expect(service.reportLink({ projectId: PROJECT, month: '2026-11' }, engineer())).rejects.toBeInstanceOf(ForbiddenException)
  })

  it('opens the PDF its own link names', async () => {
    const { service } = linked()
    const link = await service.reportLink({ projectId: PROJECT, month: '2026-11', fuel: 'petrol' }, engineer())
    const file = await service.reportFile(queryOf(link.url), READERS)
    expect(file.fileName).toBe('KIPL-petrol-report-2026-11.pdf')
    expect(file.pdf.subarray(0, 5).toString()).toBe('%PDF-')
  })

  it('refuses a link that was altered, has lapsed, or names someone no longer allowed', async () => {
    const { service, people } = linked()
    const q = queryOf((await service.reportLink({ projectId: PROJECT, month: '2026-11' }, engineer())).url)
    // Another month, fuel or person on the same signature.
    for (const changed of [{ month: '2026-10' }, { fuel: 'petrol' }, { uid: 'u2' }, { sig: '0'.repeat(32) }]) {
      await expect(service.reportFile({ ...q, ...changed }, READERS)).rejects.toBeInstanceOf(ForbiddenException)
    }
    // Ten minutes and a second later.
    const now = jest.spyOn(Date, 'now').mockReturnValue((Number(q.exp) + 1) * 1000)
    await expect(service.reportFile(q, READERS)).rejects.toBeInstanceOf(ForbiddenException)
    now.mockRestore()
    // Deactivated, or moved to a role that cannot read the register, since the link was made.
    people[0].role = 'viewer'
    await expect(service.reportFile(q, READERS)).rejects.toBeInstanceOf(ForbiddenException)
    people[0].role = 'engineer'; people[0].isActive = false
    await expect(service.reportFile(q, READERS)).rejects.toBeInstanceOf(ForbiddenException)
  })

  it('refuses the link once the user is taken off the project', async () => {
    const { service, projects } = linked()
    const q = queryOf((await service.reportLink({ projectId: PROJECT, month: '2026-11' }, engineer())).url)
    projects.allowedProjectIds.mockResolvedValue(['another-project'] as any)
    await expect(service.reportFile(q, READERS)).rejects.toBeInstanceOf(ForbiddenException)
  })
})
