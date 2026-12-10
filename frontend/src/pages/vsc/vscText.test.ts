import { describe, expect, it } from 'vitest'
import { findings, longDate, metres, parseSheet, period, sheetDate, siteTime } from './vscText'
import type { VscEvent, VscSummary } from '@/api/vsc.api'

describe('VSC words and numbers', () => {
  it('writes dates and periods', () => {
    expect(longDate('2026-09-12')).toBe('12 Sep 2026')
    expect(longDate('2026-09-12', false)).toBe('12 Sep')
    expect(longDate(null)).toBe('—')
    expect(period('2026-09-24', '2026-09-24')).toBe('24 Sep')
    expect(period('2026-09-29', '2026-10-03')).toBe('29 Sep – 3 Oct')
  })

  it('shows a stored instant on the site clock, whatever the browser zone', () => {
    expect(siteTime('2026-08-19T05:19:00.000Z')).toBe('19 Aug 2026, 10:49')
    expect(siteTime('2026-09-01T19:00:00.000Z')).toBe('2 Sep 2026, 00:30')
  })

  it('groups metres the Indian way', () => {
    expect(metres(11089.8)).toBe('11,089.8 m')
    expect(metres(null)).toBe('—')
  })
})

describe('sheetDate', () => {
  it('reads the ways the sheets write dates', () => {
    expect(sheetDate('10-Jul-2026')).toBe('2026-07-10')
    expect(sheetDate('10 Sept 2026')).toBe('2026-09-10')
    expect(sheetDate('10/07/2026')).toBe('2026-07-10')
    expect(sheetDate('9.8.26')).toBe('2026-08-09')
    expect(sheetDate('2026-7-9')).toBe('2026-07-09')
    expect(sheetDate('yesterday')).toBe('yesterday')
  })
})

describe('parseSheet', () => {
  it('reads rows copied from the Keller sheet in Excel, by their headings', () => {
    const text = [
      'Sl. No.\tStone Column No.\tColumn depth from EGL (m)\tColumn depth from COL (m)\tNos of Bucket Stone\tQuantity Cum\tRemarks',
      '1\tT5\t8.87\t6.30\t4.0\t5.57\t',
      '2\tT7\t8.66\t6.09\t4.0\t5.57\tok',
      'Nos\t7\t\t61.72\t\t39.00\t',
    ].join('\n')
    const p = parseSheet(text)
    expect(p.headed).toBe(true)
    expect(p.problems).toEqual([])
    expect(p.rows).toEqual([
      { label: 'T5', depthEglM: 8.87, lengthM: 6.3, stoneBuckets: 4, stoneM3: 5.57 },
      { label: 'T7', depthEglM: 8.66, lengthM: 6.09, stoneBuckets: 4, stoneM3: 5.57 },
    ])
    expect(p.lines).toEqual([2, 3])
  })

  it('reads a CSV with no heading row in the template order, quotes and all', () => {
    const p = parseSheet('897,19-Aug-2026,day,8.70,6.12,4,5.57,"DPR 2.1, page 1"\n898,19/08/2026,Night,,6.10,,,')
    expect(p.headed).toBe(false)
    expect(p.rows).toEqual([
      { label: '897', installedOn: '2026-08-19', shift: 'day', depthEglM: 8.7, lengthM: 6.12, stoneBuckets: 4, stoneM3: 5.57, sheetRef: 'DPR 2.1, page 1' },
      { label: '898', installedOn: '2026-08-19', shift: 'Night', lengthM: 6.1 },
    ])
  })

  it('says which line has a figure that is not a number, and leaves that row out', () => {
    const p = parseSheet('Column,Length\n897,6.1\n898,six')
    expect(p.rows).toEqual([{ label: '897', lengthM: 6.1 }])
    expect(p.problems).toEqual(['Line 3: "six" is not a number for length.'])
  })

  it('flags figures with no column number', () => {
    expect(parseSheet('Column,Length\n,6.1').problems).toEqual(['Line 2: figures but no column number.'])
  })
})

describe('findings', () => {
  const summary = {
    scope: { columns: 1818, metres: 11090, groupTests: 2, singleTests: 2 },
    done: { columns: 1818, reportedColumns: 1656, unreportedColumns: 162, nominalMetres: 11089.8, percent: 100, complete: true },
    dates: { trialsOn: '2026-07-10', startedOn: '2026-08-19', lastReport: '2026-10-17', completedOn: '2026-10-19', calendarDays: 62, reports: 47, notices: 2, workingDays: 47, silentDays: [] },
    shifts: { day: 710, night: 946, nightShare: 0.571 },
    pace: { average: 35.2, typical: 43, best: { date: '2026-09-26', total: 53 } },
    days: [],
    unreported: [
      { from: '2026-09-24', to: '2026-09-24', days: 1, columns: 42, kind: 'gap' },
      { from: '2026-10-18', to: '2026-10-19', days: 2, columns: 21, kind: 'after' },
    ],
    causes: [{ cause: 'stone_supply', days: 2, dates: ['2026-09-10', '2026-09-11'], columns: 57, shortfall: 29 }],
    parties: [{ party: 'kipl', days: 2, shortfall: 29 }, { party: 'keller', days: 1, shortfall: 31 }],
    columns: { total: 1818, dated: 1556, undated: 262, undatedRanges: [], flagged: 11, trials: 7, trialMetres: 42.73, measured: 0, measuredMetres: 0, measuredStoneM3: 0 },
    tests: { group: { scope: 2, done: 2, withResults: 1 }, single: { scope: 2, done: 1, withResults: 1 }, unsigned: ['RSLT-1'] },
    anomalies: [], checks: [],
  } as unknown as VscSummary
  const events = [
    { id: 'e', occurredAt: '2026-10-15T18:14:00.000Z', title: 'Keller: manpower and machines idle waiting for stone', status: 'open' },
    { id: 'f', occurredAt: '2026-08-19T05:19:00.000Z', title: 'First column', status: 'info' },
  ] as unknown as VscEvent[]

  it('leads with completion, then what the record lacks, then who lost which days', () => {
    const f = findings(summary, events)
    expect(f.map(x => x.tone)).toEqual(['good', 'warn', 'warn', 'bad', 'info', 'bad', 'warn'])
    expect(f[0].text).toBe('All 1,818 columns are done (19 Aug 2026 to 19 Oct 2026): 1,656 reported day by day, 162 on days with no report.')
    expect(f[1].text).toBe("No daily report covers 162 columns: 42 on 24 Sep; 21 after the last report (18 Oct – 19 Oct). Their dates come only from Keller's signed sheets.")
    expect(f[2].text).toContain('None has been entered from the signed sheets')
    expect(f[3].text).toBe('2 low days are put down to KIPL, about 29 columns short; stone supply on 10 Sep, 11 Sep. Expect Keller to claim idle time for these.')
    expect(f[5].text).toBe('2 load tests of 4 have no readings on record, and the RSLT-1 sheet is not signed by KIPL or UEED.')
    expect(f[6].text).toBe('Still open: Keller: manpower and machines idle waiting for stone (15 Oct).')
  })
})
