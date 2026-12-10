/**
 * The site plan of every column, coloured by the day it was reported, and its
 * key. Shared by the register and the A4 report, so both draw the same thing.
 */
import { useMemo } from 'react'
import type { VscColumn } from '@/api/vsc.api'
import { RAMP, rampColour, type MapFilter } from './vscChartOptions'
import { count, longDate, period } from './vscText'

// ── The column map ────────────────────────────────────────────────────────

export interface MapProps {
  columns: VscColumn[]
  from: string | null
  to: string | null
  filter?: MapFilter
  highlight?: string | null
  selected?: string | null
  onSelect?: (c: VscColumn) => void
  /** Larger dots and no interaction, for paper. */
  print?: boolean
}

/** Every column at its surveyed position, north up, to scale. */
export function ColumnMap({ columns, from, to, filter = 'all', highlight, selected, onSelect, print }: MapProps) {
  const placed = useMemo(() => columns.filter(c => c.easting != null && c.northing != null), [columns])
  const box = useMemo(() => {
    const es = placed.map(c => c.easting as number), ns = placed.map(c => c.northing as number)
    const pad = 6
    return { minE: Math.min(...es) - pad, maxE: Math.max(...es) + pad, minN: Math.min(...ns) - pad, maxN: Math.max(...ns) + pad }
  }, [placed])
  if (!placed.length) return null
  const w = box.maxE - box.minE, h = box.maxN - box.minN
  const span = from && to ? Math.max(1, Date.parse(to) - Date.parse(from)) : 1
  const colour = (c: VscColumn) => (c.installedOn && from ? rampColour((Date.parse(c.installedOn) - Date.parse(from)) / span) : '#ffffff')
  const dim = (c: VscColumn) =>
    filter === 'undated' ? !!c.installedOn : filter === 'flagged' ? !c.dateNote : filter === 'measured' ? c.lengthM == null : false
  const r = print ? 1.05 : 0.95
  const bar = 20 // a 20 m scale bar
  return (
    <svg className="vsc-map" viewBox={`0 0 ${w.toFixed(1)} ${h.toFixed(1)}`} role="img"
      aria-label={`Site plan of ${placed.length} stone columns, coloured by the date each was reported`}>
      <rect x={0} y={0} width={w} height={h} fill="#f8fafc" />
      {placed.map(c => {
        const x = (c.easting as number) - box.minE
        const y = box.maxN - (c.northing as number)
        const on = c.label === selected
        const hit = highlight && c.label === highlight
        return (
          <circle key={c.id} cx={x.toFixed(2)} cy={y.toFixed(2)} r={on || hit ? r * 1.6 : r}
            fill={colour(c)} fillOpacity={dim(c) ? 0.12 : 1}
            stroke={on || hit ? '#0f172a' : c.lengthM != null ? '#0f766e' : c.installedOn ? 'none' : '#94a3b8'}
            strokeWidth={on || hit ? 0.5 : c.lengthM != null ? 0.45 : 0.3} strokeDasharray={c.installedOn ? undefined : '0.5 0.35'}
            style={onSelect && !print ? { cursor: 'pointer' } : undefined}
            onClick={onSelect && !print ? () => onSelect(c) : undefined}>
            {!print && <title>{`Column ${c.label}: ${c.installedOn ? longDate(c.installedOn) : 'no date in any report'}${c.lengthM != null ? `, ${c.lengthM} m measured` : ''}`}</title>}
          </circle>
        )
      })}
      {/* North arrow and a 20 m scale bar, in plan metres. */}
      <g transform={`translate(${w - 6}, 8)`} fill="#334155">
        <path d="M0 -4 L2.2 3 L0 1.6 L-2.2 3 Z" />
        <text y={8.5} textAnchor="middle" fontSize={3.4} fontWeight={700}>N</text>
      </g>
      <g transform={`translate(4, ${h - 4})`} fill="#334155">
        <rect width={bar} height={0.9} />
        <text x={bar / 2} y={-1.6} textAnchor="middle" fontSize={3}>{bar} m</text>
      </g>
    </svg>
  )
}

/** The map's key: what the colours and rings mean, with the first and last dates. */
export function MapLegend({ from, to, undated, measured }: { from: string | null; to: string | null; undated: number; measured: number }) {
  return (
    <div className="vsc-map-legend">
      <span className="vsc-ramp"><i style={{ background: `linear-gradient(90deg, ${RAMP.join(',')})` }} />{from && to ? period(from, to) : 'Reported date'}</span>
      <span><i className="vsc-dot-undated" />No date in any report ({count(undated)})</span>
      <span><i className="vsc-dot-measured" />Measured from a signed sheet ({count(measured)})</span>
    </div>
  )
}
