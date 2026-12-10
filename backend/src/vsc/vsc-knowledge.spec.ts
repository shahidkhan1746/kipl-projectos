import { dailyDoc, eventDoc, longDate, siteTime, testDoc } from './vsc-knowledge'

describe('VSC knowledge documents', () => {
  it('writes dates in full and times on the site clock', () => {
    expect(longDate('2026-09-12')).toBe('12 Sep 2026')
    expect(longDate(null)).toBe('not recorded')
    // 10:49 in Srinagar is 05:19 UTC.
    expect(siteTime(new Date('2026-08-19T05:19:00Z'))).toBe('19 Aug 2026, 10:49 IST')
    // 00:30 IST on 2 Sep is still 1 Sep in UTC: the site's date wins.
    expect(siteTime(new Date('2026-09-01T19:00:00Z'))).toBe('2 Sep 2026, 00:30 IST')
  })

  it('says what a day produced, why it was low, who it is put down to, and which columns', () => {
    const d = dailyDoc({
      id: 'd1', projectId: 'p1', workDate: '2026-09-12', entryKind: 'report', dayCols: 6, nightCols: 21, cumulativeReported: 880,
      cause: 'stone_supply', party: 'kipl', remarks: 'Stone short on the day shift.', corrections: ['Column 1220 was already reported on 2026-09-01.'],
      sourceText: 'Dear all, ...', sourcePostedAt: new Date('2026-09-14T02:51:00Z'), sourceSender: 'Saket Kumar (Keller)',
    }, 1818, 6.1, ['919', '955'])
    expect(d.sourceId).toBe('vsc_daily_d1')
    expect(d.sourceName).toBe('VSC daily report: 12 Sep 2026')
    expect(d.text).toContain('VSC daily report for 12 Sep 2026: 27 stone columns (day shift 6, night shift 21), 164.7 m at the nominal 6.1 m. Running total 880 of 1818.')
    expect(d.text).toContain('Low output: stone supply; put down to KIPL.')
    expect(d.text).toContain('Columns first named in this report (2): 919, 955.')
    expect(d.text).toContain('Read with corrections: Column 1220 was already reported on 2026-09-01.')
    expect(d.text).toContain('Source: WhatsApp message from Saket Kumar (Keller), 14 Sep 2026, 08:21 IST.')
  })

  it('writes a notice as a day without columns', () => {
    const d = dailyDoc({
      id: 'd2', projectId: 'p1', workDate: '2026-09-06', entryKind: 'notice', dayCols: 0, nightCols: 0, cumulativeReported: null,
      cause: 'load_test', party: 'neutral', remarks: null, corrections: [], sourceText: null, sourcePostedAt: null, sourceSender: null,
    }, 1818, 6.1, [])
    expect(d.text.split('\n')[0]).toBe('VSC notice for 6 Sep 2026: no stone columns that day.')
    expect(d.text).toContain('put down to neither side')
  })

  it('gives a load test its readings and who signed the sheet', () => {
    const t = testDoc({
      id: 't1', projectId: 'p1', code: 'RSLT-1', kind: 'single', pointConfirmedOn: null, startedAt: null, completedOn: '2026-10-22',
      designLoadT: 67.5, stages: [], maxSettlementMm: 4.12, netSettlementMm: 2.86, reboundMm: 1.26, status: 'results', resultNote: null,
      signatures: { keller: true, kipl: false, ueed: false },
    })
    expect(t.text).toContain('Completed 22 Oct 2026.')
    expect(t.text).toContain('Net settlement 2.86 mm, rebound 1.26 mm.')
    expect(t.text).toContain('Sheet signatures: Keller signed, KIPL blank, UEED blank.')
  })

  it('dates an incident by the site clock', () => {
    const e = eventDoc({
      id: 'e1', projectId: 'p1', occurredAt: new Date('2026-10-15T18:14:00Z'), kind: 'commercial', raisedBy: 'keller', author: 'Saket Kumar (Keller)',
      title: 'Keller: manpower and machines idle waiting for stone', detail: null, party: 'kipl', status: 'open', followUp: null, sourceText: null,
    })
    expect(e.text.split('\n')[0]).toBe('VSC commercial on 15 Oct 2026, 23:44 IST: Keller: manpower and machines idle waiting for stone.')
    expect(e.sourceName).toBe('VSC commercial: Keller: manpower and machines idle waiting for stone (15 Oct 2026)')
  })
})
