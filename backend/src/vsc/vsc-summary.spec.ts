import { addDays, daysBetween, median, period, ranges, vscSummary, type ColumnIn, type DailyIn, type TestIn, type WorkIn } from './vsc-summary'

const work = (over: Partial<WorkIn> = {}): WorkIn => ({
  scopeColumns: 100, scopeMetres: 610, nominalLengthM: 6.1, scopeGroupTests: 2, scopeSingleTests: 2,
  trialsOn: '2026-07-10', startedOn: '2026-08-01', completedOn: null, ...over,
})

const report = (date: string, day: number, night: number, cumulative: number | null, over: Partial<DailyIn> = {}): DailyIn => ({
  workDate: date, entryKind: 'report', dayCols: day, nightCols: night, cumulativeReported: cumulative, cause: null, party: null, corrections: [], ...over,
})

const col = (no: number, installedOn: string | null, over: Partial<ColumnIn> = {}): ColumnIn => ({
  label: String(no), isTrial: false, columnNo: no, installedOn, dateNote: null, lengthM: null, stoneM3: null, ...over,
})

describe('helpers', () => {
  it('walks dates across a month end', () => {
    expect(addDays('2026-08-31', 1)).toBe('2026-09-01')
    expect(daysBetween('2026-09-29', '2026-10-03')).toBe(4)
  })
  it('takes the median of odd and even lists, and none of nothing', () => {
    expect(median([5, 1, 3])).toBe(3)
    expect(median([4, 1, 3, 2])).toBe(2.5)
    expect(median([])).toBeNull()
  })
  it('says a period the way a person would', () => {
    expect(period('2026-09-24', '2026-09-24')).toBe('on 24 Sep 2026')
    expect(period('2026-09-29', '2026-10-03')).toBe('between 29 Sep and 3 Oct 2026')
    expect(period('2026-12-30', '2027-01-02')).toBe('between 30 Dec 2026 and 2 Jan 2027')
  })
  it('compresses column numbers into runs', () => {
    expect(ranges([10, 1, 2, 3, 7, 9, 3])).toEqual(['1–3', '7', '9–10'])
  })
})

describe('vscSummary: progress', () => {
  it('finds columns done on days nobody reported, from the running totals', () => {
    const s = vscSummary(work(), [
      report('2026-08-01', 5, 5, 10),
      report('2026-08-03', 6, 6, 30),
    ], [], [])
    expect(s.unreported).toEqual([{ from: '2026-08-02', to: '2026-08-02', days: 1, columns: 8, kind: 'gap' }])
    const gap = s.days.find(d => d.date === '2026-08-02')!
    expect([gap.kind, gap.unreported, gap.cumulative]).toEqual(['no_report', true, null])
    expect(s.done).toMatchObject({ columns: 30, reportedColumns: 22, unreportedColumns: 8, nominalMetres: 183 })
  })

  it('counts a day with no report and no jump in the total as silent, not as unreported work', () => {
    const s = vscSummary(work(), [
      report('2026-08-01', 5, 5, 10),
      report('2026-08-03', 6, 6, 22),
    ], [], [])
    expect(s.unreported).toEqual([])
    expect(s.dates.silentDays).toEqual(['2026-08-02'])
    expect(s.days.find(d => d.date === '2026-08-02')!.cumulative).toBe(10)
  })

  it('keeps the running total through a "no VSC work" notice', () => {
    const s = vscSummary(work(), [
      report('2026-08-01', 5, 5, 10),
      { ...report('2026-08-02', 0, 0, null), entryKind: 'notice', cause: 'load_test', party: 'neutral' },
      report('2026-08-03', 6, 6, 22),
    ], [], [])
    expect(s.days.map(d => [d.kind, d.cumulative])).toEqual([['report', 10], ['notice', 10], ['report', 22]])
    expect(s.dates).toMatchObject({ reports: 2, notices: 1, workingDays: 2, silentDays: [] })
  })

  it('puts the columns announced after the last report on the days up to completion', () => {
    const s = vscSummary(work({ completedOn: '2026-08-05' }), [
      report('2026-08-01', 40, 40, 80),
      report('2026-08-02', 5, 5, 90),
    ], [], [])
    expect(s.unreported).toEqual([{ from: '2026-08-03', to: '2026-08-05', days: 3, columns: 10, kind: 'after' }])
    expect(s.days.map(d => d.cumulative)).toEqual([80, 90, null, null, 100])
    expect(s.done).toMatchObject({ columns: 100, percent: 100, complete: true })
  })

  it('says so when a running total goes backwards', () => {
    const s = vscSummary(work(), [report('2026-08-01', 5, 5, 10), report('2026-08-02', 5, 5, 15)], [], [])
    expect(s.anomalies).toEqual(['2026-08-02: the running total (15) is 5 below the previous total plus the day\'s shifts.'])
  })

  it('works out shifts, the average and a typical full day', () => {
    const s = vscSummary(work(), [
      report('2026-08-01', 20, 24, 44),
      report('2026-08-02', 18, 22, 84),
      report('2026-08-03', 0, 8, 92, { cause: 'load_test', party: 'neutral' }),
      report('2026-08-04', 22, 26, 140),
    ], [], [])
    expect(s.shifts).toEqual({ day: 60, night: 80, nightShare: 0.571 })
    expect(s.pace.average).toBe(35)
    expect(s.pace.typical).toBe(44) // the median of the three clean days, not the load-test day
    expect(s.pace.best).toEqual({ date: '2026-08-04', total: 48 })
  })
})

describe('vscSummary: days lost', () => {
  it('tallies causes and who they are put down to, with a shortfall against a typical day', () => {
    const s = vscSummary(work(), [
      report('2026-08-01', 20, 20, 40),
      report('2026-08-02', 20, 20, 80),
      report('2026-08-03', 6, 21, 107, { cause: 'stone_supply', party: 'kipl' }),
      report('2026-08-04', 12, 0, 119, { cause: 'keller_plant', party: 'keller' }),
      report('2026-08-05', 10, 20, 149, { cause: 'stone_supply', party: 'disputed' }),
      report('2026-08-06', 21, 0, 170, { cause: 'platform', party: null }),
    ], [], [])
    expect(s.causes).toEqual([
      { cause: 'stone_supply', days: 2, dates: ['2026-08-03', '2026-08-05'], columns: 57, shortfall: 23 },
      { cause: 'keller_plant', days: 1, dates: ['2026-08-04'], columns: 12, shortfall: 28 },
      { cause: 'platform', days: 1, dates: ['2026-08-06'], columns: 21, shortfall: 19 },
    ])
    expect(s.parties).toEqual(expect.arrayContaining([
      { party: 'kipl', days: 1, shortfall: 13 },
      { party: 'disputed', days: 1, shortfall: 10 },
      { party: 'keller', days: 1, shortfall: 28 },
      { party: 'unassigned', days: 1, shortfall: 19 },
    ]))
  })
})

describe('vscSummary: the columns and the tests', () => {
  it('counts dated, undated, flagged, trial and measured columns', () => {
    const s = vscSummary(work(), [], [
      col(1, '2026-08-01', { lengthM: 6.2, stoneM3: 5.6 }),
      col(2, '2026-08-01', { dateNote: 'Named again on 2026-08-04; the first report (2026-08-01) is used.' }),
      col(3, null), col(4, null), col(7, null),
      { label: 'T1', isTrial: true, columnNo: null, installedOn: '2026-07-10', dateNote: null, lengthM: 6.18, stoneM3: 5.57 },
      { label: 'T2', isTrial: true, columnNo: null, installedOn: '2026-07-10', dateNote: null, lengthM: 6.02, stoneM3: 5.57 },
    ], [])
    expect(s.columns).toEqual({
      total: 5, dated: 2, undated: 3, undatedRanges: ['3–4', '7'], flagged: 1,
      trials: 2, trialMetres: 12.2, measured: 1, measuredMetres: 6.2, measuredStoneM3: 5.6,
    })
  })

  it('tallies load tests against the scope and names the unsigned sheet', () => {
    const tests: TestIn[] = [
      { code: 'RGLT-1', kind: 'group', status: 'results', signatures: null },
      { code: 'RGLT-2', kind: 'group', status: 'no_results', signatures: null },
      { code: 'RSLT-1', kind: 'single', status: 'results', signatures: { keller: true, kipl: false, ueed: false } },
      { code: 'RSLT-2', kind: 'single', status: 'not_recorded', signatures: null },
    ]
    const s = vscSummary(work(), [], [], tests)
    expect(s.tests).toEqual({ group: { scope: 2, done: 2, withResults: 1 }, single: { scope: 2, done: 1, withResults: 1 }, unsigned: ['RSLT-1'] })
    expect(s.checks).toEqual(expect.arrayContaining([
      '1 group load test done without the readings on record.',
      '1 of 2 single load tests are not in the record at all.',
      'Load test sheet not signed by KIPL or UEED: RSLT-1.',
    ]))
  })

  it('says plainly that lengths are nominal until the signed sheets are entered', () => {
    const s = vscSummary(work(), [], [col(1, '2026-08-01')], [])
    expect(s.checks).toContain('No column has been entered from the signed daily sheets yet: every length is the nominal 6.1 m, not a measurement.')
  })
})
