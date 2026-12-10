import { describe, expect, it } from 'vitest'
import type { VscSummary } from '@/api/vsc.api'
import { dailyOption, progressOption, rampColour } from './vscChartOptions'

const day = (date: string, d: number | null, n: number | null, cumulative: number | null, over = {}) =>
  ({ date, kind: d == null ? 'no_report' : 'report', day: d, night: n, total: d == null ? null : (d ?? 0) + (n ?? 0), cumulative, cause: null, party: null, unreported: false, ...over })

const summary = {
  scope: { columns: 100 },
  done: { columns: 100 },
  days: [
    day('2026-09-22', 20, 20, 40),
    day('2026-09-23', null, null, null, { unreported: true }),
    day('2026-09-24', null, null, null, { unreported: true }),
    day('2026-09-25', 10, 10, 100),
  ],
  unreported: [{ from: '2026-09-23', to: '2026-09-24', days: 2, columns: 40, kind: 'gap' }],
} as unknown as VscSummary

type Series = { name: string; data: unknown[] }

describe('VSC chart options', () => {
  it('bridges a stretch with no report with a dashed line between the totals either side', () => {
    const o = progressOption(summary) as unknown as { series: Series[] }
    expect(o.series[0].data).toEqual([40, null, null, 100])
    expect(o.series[1]).toMatchObject({ name: 'No report', data: [40, null, null, 100] })
  })

  it('spreads a stretch\'s total over its days, and only its days', () => {
    const o = dailyOption(summary) as unknown as { series: Series[] }
    const spread = o.series.find(x => x.name === 'No report')!
    expect(spread.data).toEqual([0, 20, 20, 0])
    expect(o.series.find(x => x.name === 'Day shift')!.data).toEqual([20, 0, 0, 10])
  })

  it('colours the first day light and the last dark', () => {
    expect(rampColour(0)).toBe('#fde68a')
    expect(rampColour(1)).toBe('#451a03')
    expect(rampColour(2)).toBe('#451a03')
  })
})
