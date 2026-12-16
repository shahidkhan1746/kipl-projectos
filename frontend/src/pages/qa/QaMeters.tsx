import ReactECharts from 'echarts-for-react'
import { graphic } from 'echarts'
import type { EChartsOption } from 'echarts'
import { CALIBRATION_DIAL_DAYS, type StrengthMeter } from './qaMeters'

/**
 * The cube register's dials, drawn as the diesel register's fuel gauge is:
 * a dim track in three zones, a bright arc up to the needle in the colour of
 * its zone, and the reading in the middle. Both sit in .echart-unzoom so the
 * pointer stays right under the laptop scaling.
 */

type Level = 'good' | 'watch' | 'low' | 'unknown'

const PROGRESS: Record<Level, { offset: number; color: string }[]> = {
  low: [{ offset: 0, color: '#ef4444' }, { offset: 1, color: '#f97316' }],
  watch: [{ offset: 0, color: '#f97316' }, { offset: 1, color: '#facc15' }],
  good: [{ offset: 0, color: '#10b981' }, { offset: 1, color: '#2dd4bf' }],
  unknown: [{ offset: 0, color: '#64748b' }, { offset: 1, color: '#94a3b8' }],
}
const GLOW: Record<Level, string> = { low: 'rgba(239,68,68,0.75)', watch: 'rgba(250,204,21,0.6)', good: 'rgba(45,212,191,0.65)', unknown: 'rgba(148,163,184,0.4)' }

const NEEDLE = 'path://M2.9,0.7L2.9,0.7c1.4,0,2.6,1.2,2.6,2.6v115c0,1.4-1.2,2.6-2.6,2.6l0,0c-1.4,0-2.6-1.2-2.6-2.6V3.3C0.3,1.9,1.4,0.7,2.9,0.7z'

function dial({ min, max, value, level, zones, labels, centre, sub, height }: {
  min: number; max: number; value: number; level: Level
  /** [fraction of the arc, colour] stops, as ECharts' axisLine takes them. */
  zones: [number, string][]
  labels: (v: number) => string
  centre: string; sub: string; height: number
}): { option: EChartsOption; height: number } {
  const option: EChartsOption = {
    animationDuration: 1400,
    animationEasing: 'cubicOut',
    series: [
      {
        type: 'gauge', startAngle: 215, endAngle: -35, min, max, radius: '96%', z: 1,
        axisLine: { lineStyle: { width: 22, color: [[1, 'rgba(255,255,255,0.06)']] } },
        splitLine: { show: false }, axisTick: { show: false }, axisLabel: { show: false }, pointer: { show: false }, detail: { show: false },
      },
      {
        type: 'gauge', startAngle: 215, endAngle: -35, min, max, splitNumber: 5, radius: '88%', z: 2,
        axisLine: { roundCap: true, lineStyle: { width: 12, color: zones } },
        progress: {
          show: true, roundCap: true, width: 12,
          itemStyle: { color: new graphic.LinearGradient(0, 0, 1, 0, PROGRESS[level]), shadowBlur: 16, shadowColor: GLOW[level] },
        },
        axisTick: { distance: -20, length: 4, splitNumber: 4, lineStyle: { color: 'rgba(255,255,255,0.35)', width: 1 } },
        splitLine: { distance: -22, length: 10, lineStyle: { color: 'rgba(255,255,255,0.85)', width: 2 } },
        axisLabel: { distance: 28, color: 'rgba(226,232,240,0.75)', fontSize: 10, fontWeight: 700, formatter: labels },
        pointer: {
          icon: NEEDLE, length: '60%', width: 6, offsetCenter: [0, '6%'],
          itemStyle: { color: new graphic.LinearGradient(0, 0, 0, 1, [{ offset: 0, color: '#ffffff' }, { offset: 1, color: '#7dd3fc' }]), shadowBlur: 12, shadowColor: 'rgba(125,211,252,0.9)' },
        },
        anchor: { show: true, size: 16, showAbove: true, itemStyle: { color: '#0f172a', borderColor: '#7dd3fc', borderWidth: 4, shadowBlur: 14, shadowColor: 'rgba(125,211,252,0.8)' } },
        title: { show: false },
        detail: {
          valueAnimation: false,
          offsetCenter: [0, '60%'],
          formatter: () => `{l|${centre}}\n{s|${sub}}`,
          rich: {
            l: { fontSize: 26, fontWeight: 800, color: '#ffffff', textShadowColor: 'rgba(56,189,248,0.6)', textShadowBlur: 14 },
            s: { fontSize: 11, fontWeight: 600, color: 'rgba(186,230,253,0.85)', padding: [5, 0, 0, 0] },
          },
        },
        data: [{ value }],
      },
    ],
  }
  return { option, height }
}

/**
 * A grade's 28-day strength: the latest IS 456 group's mean, with the arc red
 * below the individual minimum, amber up to the group minimum, green beyond.
 */
export function StrengthGauge({ m }: { m: StrengthMeter }) {
  const span = m.max - m.min
  const at = (v: number) => Math.max(0, Math.min(1, (v - m.min) / span))
  const value = m.mean == null ? m.min : Math.max(m.min, Math.min(m.max, m.mean))
  const { option, height } = dial({
    min: m.min, max: m.max, value, level: m.level,
    zones: [[at(m.individualMin), 'rgba(239,68,68,0.32)'], [at(m.groupMin), 'rgba(245,158,11,0.32)'], [1, 'rgba(16,185,129,0.28)']],
    labels: v => `${Math.round(v)}`,
    centre: m.mean == null ? '—' : m.mean.toFixed(2),
    sub: m.mean == null ? 'no 28-day results' : `N/mm² · group ${m.group}, ${m.filled} of 4`,
    height: 210,
  })
  return (
    <div className="echart-unzoom" role="img"
      aria-label={m.mean == null ? `${m.grade}: no 28-day results yet` : `${m.grade}: group ${m.group} mean ${m.mean.toFixed(2)} N/mm² against ${m.groupMin} required`}>
      <ReactECharts option={option} style={{ height: `calc(${height}px * var(--ui-zoom))`, width: '100%' }} opts={{ renderer: 'canvas' }} notMerge />
    </div>
  )
}

/** Days left on the CTM's calibration, red in the last month, amber in the last two. */
export function CalibrationGauge({ daysLeft, level, text }: { daysLeft: number | null; level: 'ok' | 'due' | 'expired' | 'none'; text: string }) {
  const max = CALIBRATION_DIAL_DAYS
  const value = daysLeft == null ? 0 : Math.max(0, Math.min(max, daysLeft))
  const tone: Level = level === 'ok' ? (value <= 60 ? 'watch' : 'good') : level === 'due' ? 'low' : level === 'expired' ? 'low' : 'unknown'
  const { option, height } = dial({
    min: 0, max, value, level: tone,
    zones: [[30 / max, 'rgba(239,68,68,0.32)'], [60 / max, 'rgba(245,158,11,0.32)'], [1, 'rgba(16,185,129,0.28)']],
    labels: v => (v === max ? '1 yr' : `${Math.round(v)} d`),
    centre: daysLeft == null ? '—' : daysLeft < 0 ? 'Expired' : `${daysLeft} d`,
    sub: text,
    height: 250,
  })
  return (
    <div className="echart-unzoom" role="img" aria-label={`CTM calibration: ${text}`}>
      <ReactECharts option={option} style={{ height: `calc(${height}px * var(--ui-zoom))`, width: '100%' }} opts={{ renderer: 'canvas' }} notMerge />
    </div>
  )
}
