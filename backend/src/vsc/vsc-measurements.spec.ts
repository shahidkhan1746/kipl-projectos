import { checkMeasurements, normaliseLabel, validDate, type ExistingColumn } from './vsc-measurements'

const col = (label: string, over: Partial<ExistingColumn> = {}): ExistingColumn => ({
  id: `id-${label}`, label, installedOn: null, dateSource: null, dateNote: null, shift: null,
  depthEglM: null, lengthM: null, stoneBuckets: null, stoneM3: null, sheetRef: null, ...over,
})
const existing = [
  col('897', { installedOn: '2026-08-19', dateSource: 'daily_report' }),
  col('898'),
  col('899'),
  col('T1', { installedOn: '2026-07-10', dateSource: 'trial_sheet', lengthM: 6.18, stoneM3: 5.57, depthEglM: 8.75, stoneBuckets: 4 }),
]
const window = { from: '2026-07-10', to: '2026-10-19' }
const today = '2026-12-10'
const check = (rows: Parameters<typeof checkMeasurements>[0]) => checkMeasurements(rows, existing, window, today)

describe('checkMeasurements', () => {
  it('reads column numbers loosely', () => {
    expect(normaliseLabel(' 0897 ')).toBe('897')
    expect(normaliseLabel('t1')).toBe('T1')
    const { changes, errors } = check([{ label: ' 0897 ', lengthM: 6.2 }, { label: 't1', sheetRef: 'DPR 1.1' }])
    expect(errors).toEqual([])
    expect(changes.map(c => c.label)).toEqual(['897', 'T1'])
  })

  it('takes a full row from a signed sheet', () => {
    const { changes } = check([{ label: '898', installedOn: '2026-08-20', shift: 'Night', depthEglM: 8.7, lengthM: 6.13, stoneBuckets: 4, stoneM3: 5.57, sheetRef: 'DPR 2.4' }])
    expect(changes).toEqual([{
      id: 'id-898', label: '898', installedOn: '2026-08-20', shift: 'night', depthEglM: 8.7, lengthM: 6.13,
      stoneBuckets: 4, stoneM3: 5.57, sheetRef: 'DPR 2.4', dateSource: 'signed_sheet', dateNote: null,
    }])
  })

  it('lets the signed sheet correct the WhatsApp date, keeping the old one on file', () => {
    const { changes } = check([{ label: '897', installedOn: '2026-08-20', lengthM: 6.1 }])
    expect(changes[0]).toMatchObject({
      installedOn: '2026-08-20', dateSource: 'signed_sheet',
      dateNote: 'The WhatsApp report dated it 2026-08-19; the signed sheet says 2026-08-20.',
    })
  })

  it('keeps what a row leaves blank', () => {
    const { changes } = check([{ label: 'T1', lengthM: 6.2, stoneM3: '' as unknown as number, shift: ' ' }])
    expect(changes[0]).toMatchObject({ lengthM: 6.2, stoneM3: 5.57, depthEglM: 8.75, stoneBuckets: 4, shift: null, installedOn: '2026-07-10', dateSource: 'trial_sheet' })
  })

  it('says which row is wrong and why, and changes nothing', () => {
    const { changes, errors } = check([
      { label: '', lengthM: 6 },
      { label: '9999', lengthM: 6 },
      { label: '897', lengthM: 6 },
      { label: '897', lengthM: 6.1 },
      { label: '898', lengthM: 60 },
      { label: 'T1', lengthM: 9, depthEglM: 6 },
      { label: '899' },
    ])
    expect(errors).toEqual([
      { row: 1, label: '(blank)', message: 'No column number.' },
      { row: 2, label: '9999', message: 'There is no column 9999 in this work.' },
      { row: 4, label: '897', message: 'Column 897 is also on row 3.' },
      { row: 5, label: '898', message: 'Length below cut-off must be between 0.5 and 30.' },
      { row: 6, label: 'T1', message: 'Depth from ground level is less than the length below cut-off; they look swapped.' },
      { row: 7, label: '899', message: 'Nothing on this row besides the column number.' },
    ])
    expect(changes.map(c => c.label)).toEqual(['897'])
  })

  it('refuses dates that are not dates, in the future, or outside the work', () => {
    const { errors } = check([
      { label: '897', installedOn: '19/08/2026', lengthM: 6 },
      { label: '898', installedOn: '2026-12-25', lengthM: 6 },
      { label: 'T1', installedOn: '2026-06-30', lengthM: 6 },
    ])
    expect(errors.map(e => e.message)).toEqual([
      '"19/08/2026" is not a date (use YYYY-MM-DD).',
      'The date is in the future.',
      'The date is before the work started (2026-07-10).',
    ])
    expect(check([{ label: '897', installedOn: '2026-11-01', lengthM: 6 }]).errors[0].message).toBe('The date is after the work was completed (2026-10-19).')
    expect(check([{ label: '897', installedOn: '2026-02-30', lengthM: 6 }]).errors[0].message).toBe('"2026-02-30" is not a date (use YYYY-MM-DD).')
  })

  it('knows a real date from a date-shaped string', () => {
    expect([validDate('2026-02-28'), validDate('2026-02-30'), validDate('2026-13-01'), validDate('26-02-01')]).toEqual([true, false, false, false])
  })

  it('refuses a shift that is neither day nor night', () => {
    expect(check([{ label: '897', shift: 'evening', lengthM: 6 }]).errors[0].message).toBe('Shift must be day or night.')
  })
})
