/**
 * Chart options for the VSC register and its report: progress against scope,
 * each day's columns by shift, a load test's settlement under load, and the
 * colour ramp of the column map. Shared, so the screen and the paper agree.
 */
import type { VscLoadTest, VscSummary } from '@/api/vsc.api'
import { CAUSE_LABEL, PARTY_LABEL, count, longDate } from './vscText'

const AXIS = { color: '#64748b', fontSize: 10, fontFamily: 'Inter, system-ui, sans-serif' }
export const SHIFT_COLOURS = { day: '#f59e0b', night: '#1e3a5f' }
export const PARTY_COLOURS: Record<string, string> = { kipl: '#dc2626', keller: '#7c3aed', neutral: '#0284c7', disputed: '#d97706', unassigned: '#94a3b8' }

const short = (iso: string) => longDate(iso, false)

/** Columns done against the scope: solid where reports give the total, dashed across days nobody reported. */
export function progressOption(s: VscSummary) {
  const dates = s.days.map(d => d.date)
  const known = s.days.map(d => (d.unreported ? null : d.cumulative))
  const bridges = s.unreported.map(p => {
    const before = dates.indexOf(p.from) - 1
    const after = p.kind === 'after' ? dates.indexOf(p.to) : dates.indexOf(p.to) + 1
    const data: (number | null)[] = dates.map(() => null)
    if (before >= 0) data[before] = s.days[before].cumulative
    if (after >= 0 && after < dates.length) data[after] = s.days[after].cumulative
    return {
      name: 'No report', type: 'line', data, connectNulls: true, symbol: 'none', z: 1,
      lineStyle: { color: '#d97706', width: 2, type: 'dashed' },
      tooltip: { show: false },
    }
  })
  return {
    animation: false,
    grid: { left: 52, right: 18, top: 24, bottom: 28 },
    tooltip: { trigger: 'axis', valueFormatter: (v: number | null) => (v == null ? 'not reported' : `${count(v)} columns`) },
    xAxis: { type: 'category', data: dates.map(short), boundaryGap: false, axisTick: { show: false }, axisLine: { lineStyle: { color: '#cbd5e1' } }, axisLabel: { ...AXIS, interval: 6 } },
    yAxis: { type: 'value', max: Math.max(s.scope.columns, s.done.columns), axisLabel: AXIS, splitLine: { lineStyle: { color: '#eef1f5' } } },
    series: [
      {
        name: 'Columns done', type: 'line', data: known, connectNulls: false, symbol: 'none', z: 2,
        lineStyle: { color: '#0f766e', width: 2.5 },
        areaStyle: { color: { type: 'linear', x: 0, y: 0, x2: 0, y2: 1, colorStops: [{ offset: 0, color: 'rgba(15,118,110,.20)' }, { offset: 1, color: 'rgba(15,118,110,0)' }] } },
        markLine: {
          symbol: 'none', silent: true, lineStyle: { color: '#94a3b8', type: 'dotted' },
          label: { formatter: `Scope ${count(s.scope.columns)}`, color: '#64748b', fontSize: 10, position: 'insideEndTop' },
          data: [{ yAxis: s.scope.columns }],
        },
      },
      ...bridges,
    ],
  }
}

/** Each day's columns, day shift under night shift; stretches with no report shaded and counted; low days marked by who they are put down to. */
export function dailyOption(s: VscSummary) {
  const dates = s.days.map(d => d.date)
  // A stretch with no report: its total is known, its days aren't, so it is spread evenly and drawn as such.
  const spread = new Map<string, number>()
  for (const p of s.unreported) for (const d of s.days) if (d.date >= p.from && d.date <= p.to) spread.set(d.date, Math.round((p.columns / p.days) * 10) / 10)
  const marks = s.days
    .map((d, i) => (d.cause ? { value: [i, (d.total ?? 0) + 3], cause: d.cause, party: d.party ?? 'unassigned', itemStyle: { color: PARTY_COLOURS[d.party ?? 'unassigned'] } } : null))
    .filter(Boolean)
  return {
    animation: false,
    grid: { left: 40, right: 14, top: 26, bottom: 28 },
    tooltip: {
      trigger: 'axis', axisPointer: { type: 'shadow' },
      formatter: (items: { dataIndex: number }[]) => {
        const d = s.days[items[0]?.dataIndex ?? 0]
        if (!d) return ''
        const head = `<b>${longDate(d.date)}</b>`
        if (d.unreported) {
          const p = s.unreported.find(x => d.date >= x.from && d.date <= x.to)
          return `${head}<br/>No report. ${p ? `${p.columns} columns over ${p.days === 1 ? 'this day' : `${p.days} days`} by the running totals` : ''}; drawn spread evenly.`
        }
        if (d.kind === 'no_report') return `${head}<br/>No report, and no columns by the running total.`
        const why = d.cause ? `<br/>${CAUSE_LABEL[d.cause]} · ${PARTY_LABEL[d.party ?? 'unassigned']}` : ''
        return `${head}<br/>Day ${d.day ?? 0} · Night ${d.night ?? 0} · <b>${d.total ?? 0}</b>${why}`
      },
    },
    xAxis: { type: 'category', data: dates.map(short), axisTick: { show: false }, axisLine: { lineStyle: { color: '#cbd5e1' } }, axisLabel: { ...AXIS, interval: 6 } },
    yAxis: { type: 'value', axisLabel: AXIS, splitLine: { lineStyle: { color: '#eef1f5' } } },
    series: [
      { name: 'Day shift', type: 'bar', stack: 'cols', data: s.days.map(d => d.day ?? 0), barMaxWidth: 9, itemStyle: { color: SHIFT_COLOURS.day } },
      { name: 'Night shift', type: 'bar', stack: 'cols', data: s.days.map(d => d.night ?? 0), barMaxWidth: 9, itemStyle: { color: SHIFT_COLOURS.night, borderRadius: [2, 2, 0, 0] } },
      {
        name: 'No report', type: 'bar', stack: 'cols', data: s.days.map(d => spread.get(d.date) ?? 0), barMaxWidth: 9,
        itemStyle: { color: 'rgba(217,119,6,.28)', borderColor: '#d97706', borderWidth: 1, borderType: 'dashed' },
      },
      { name: 'Low day', type: 'scatter', data: marks, symbol: 'triangle', symbolSize: 7, symbolRotate: 180, tooltip: { show: false } },
    ],
  }
}

/** Load against settlement, settlement growing downward as on the test sheet. */
export function loadCurveOption(t: VscLoadTest) {
  const pts = t.stages.filter(s => s.settlementMm != null && (s.actualT ?? s.theoreticalT) != null)
  return {
    animation: false,
    grid: { left: 46, right: 14, top: 14, bottom: 34 },
    tooltip: { trigger: 'item', formatter: (p: { data: [number, number]; dataIndex: number }) => `${pts[p.dataIndex]?.label}: ${p.data[0]} t, ${p.data[1]} mm` },
    xAxis: { type: 'value', name: 'Load, t', nameLocation: 'middle', nameGap: 22, nameTextStyle: AXIS, axisLabel: AXIS, splitLine: { lineStyle: { color: '#eef1f5' } } },
    yAxis: { type: 'value', name: 'mm', inverse: true, nameTextStyle: AXIS, axisLabel: AXIS, splitLine: { lineStyle: { color: '#eef1f5' } } },
    series: [{
      type: 'line', data: pts.map(s => [s.actualT ?? s.theoreticalT, s.settlementMm]), symbolSize: 6,
      lineStyle: { color: '#0f766e', width: 2 }, itemStyle: { color: '#0f766e' },
    }],
  }
}

export type MapFilter = 'all' | 'undated' | 'flagged' | 'measured'

/** Earliest days light stone, latest dark earth: the order the ground was treated. */
export const RAMP = ['#fde68a', '#fbbf24', '#f59e0b', '#ea580c', '#c2410c', '#9a3412', '#7c2d12', '#451a03']
export function rampColour(t: number) {
  const x = Math.max(0, Math.min(1, t)) * (RAMP.length - 1)
  const i = Math.floor(x)
  const a = RAMP[i], b = RAMP[Math.min(i + 1, RAMP.length - 1)]
  const f = x - i
  const mix = (k: number) => Math.round(parseInt(a.slice(k, k + 2), 16) * (1 - f) + parseInt(b.slice(k, k + 2), 16) * f).toString(16).padStart(2, '0')
  return `#${mix(1)}${mix(3)}${mix(5)}`
}
