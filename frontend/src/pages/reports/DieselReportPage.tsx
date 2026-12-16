import { useEffect, useMemo, useState } from 'react'
import { Link, useSearchParams } from 'react-router-dom'
import { useQuery } from '@tanstack/react-query'
import ReactECharts from 'echarts-for-react'
import { ArrowLeft, CaretLeft, CaretRight, FilePdf, PencilSimple } from '@phosphor-icons/react'
import { fuelApi, type FuelType, type MonthlyReport, type PumpLine } from '@/api/fuel.api'
import { projectsApi } from '@/api/projects.api'
import { useAuthStore } from '@/store/auth.store'
import {
  change, comparedWith, dayMonth, efficiency, findings, gapText, litres, monthName, monthShort, pct, perLitre, resolveDieselSignOff, rupees,
} from './dieselReportInsights'
import './DieselReport.css'

const svg = { renderer: 'svg' as const }
const AXIS = { color: '#64748b', fontSize: 10, fontFamily: 'Inter, system-ui, sans-serif' }

/** Today on site, as the register reads it. */
const siteToday = () => new Intl.DateTimeFormat('en-CA', { timeZone: 'Asia/Kolkata' }).format(new Date())

function shift(month: string, by: number) {
  const d = new Date(Date.UTC(Number(month.slice(0, 4)), Number(month.slice(5, 7)) - 1 + by, 1))
  return `${d.getUTCFullYear()}-${String(d.getUTCMonth() + 1).padStart(2, '0')}`
}

/** A change against last month as a chip: up is spent more, so amber; down green. */
function Delta({ now, before, label }: { now: number; before: number; label: string }) {
  const c = change(now, before)
  if (c == null) return null
  const kind = Math.abs(c) < 0.005 ? 'flat' : c > 0 ? 'up' : 'down'
  return (
    <span className={`drp-delta drp-delta-${kind}`} title={`Against ${label}`}>
      {kind === 'flat' ? 'same as ' + label : `${kind === 'up' ? '▲' : '▼'} ${pct(c)} vs ${label}`}
    </span>
  )
}

function Kpi({ label, value, sub, bad }: { label: string; value: string; sub?: React.ReactNode; bad?: boolean }) {
  return (
    <div className={`drp-kpi${bad ? ' drp-kpi-bad' : ''}`}>
      <span className="drp-kpi-label">{label}</span>
      <span className="drp-kpi-value">{value}</span>
      {sub && <span className="drp-kpi-sub">{sub}</span>}
    </div>
  )
}

function Section({ n, title, aside, children, breakBefore }: { n: string; title: string; aside?: string; children: React.ReactNode; breakBefore?: boolean }) {
  return (
    <section className={`drp-sec${breakBefore ? ' drp-break' : ''}`}>
      <div className="drp-sec-head">
        <span className="drp-sec-num">{n}</span>
        <h2>{title}</h2>
        {aside && <p>{aside}</p>}
      </div>
      {children}
    </section>
  )
}

/** Litres issued each day as bars, the stock each night as a line, deliveries marked on it. */
function dailyOption(r: MonthlyReport) {
  const days = r.daily.map(d => String(Number(d.date.slice(8))))
  return {
    animation: false,
    grid: { left: 46, right: 54, top: 22, bottom: 26 },
    tooltip: { trigger: 'axis', valueFormatter: (v: number) => litres(v) },
    xAxis: { type: 'category', data: days, axisTick: { show: false }, axisLine: { lineStyle: { color: '#cbd5e1' } }, axisLabel: { ...AXIS, interval: days.length > 16 ? 1 : 0 } },
    yAxis: [
      { type: 'value', name: 'Issued, L', nameTextStyle: AXIS, axisLabel: AXIS, splitLine: { lineStyle: { color: '#eef1f5' } } },
      { type: 'value', name: 'Stock, L', nameTextStyle: AXIS, axisLabel: AXIS, splitLine: { show: false } },
    ],
    series: [
      { name: 'Issued', type: 'bar', data: r.daily.map(d => d.issued), barMaxWidth: 11, itemStyle: { color: '#0ea5e9', borderRadius: [3, 3, 0, 0] } },
      {
        name: 'Stock', type: 'line', yAxisIndex: 1, data: r.daily.map(d => d.balance), smooth: 0.25, symbol: 'none',
        lineStyle: { color: '#0f766e', width: 2.5 },
        areaStyle: { color: { type: 'linear', x: 0, y: 0, x2: 0, y2: 1, colorStops: [{ offset: 0, color: 'rgba(15,118,110,.18)' }, { offset: 1, color: 'rgba(15,118,110,0)' }] } },
      },
      {
        name: 'Bought', type: 'scatter', yAxisIndex: 1, symbolSize: 9, itemStyle: { color: '#f59e0b', borderColor: '#fff', borderWidth: 1.5 },
        data: r.daily.map((d, i) => (d.received > 0 ? [i, d.balance] : null)).filter(Boolean),
        label: { show: true, position: 'top', fontSize: 9.5, color: '#b45309', fontWeight: 700, formatter: (p: { dataIndex: number; data: [number, number] }) => `+${litres(r.daily[p.data[0]].received)}` },
        tooltip: { show: false },
      },
    ],
  }
}

/** Spend per month as bars, the rate paid as a line, over the trend months that had any diesel. */
function trendOption(r: MonthlyReport) {
  const first = r.trend.findIndex(t => t.received > 0 || t.issued > 0)
  const months = r.trend.slice(Math.max(0, Math.min(first < 0 ? r.trend.length - 2 : first, r.trend.length - 2)))
  return {
    animation: false,
    grid: { left: 58, right: 54, top: 22, bottom: 26 },
    tooltip: { trigger: 'axis' },
    xAxis: {
      type: 'category',
      // The month in progress is only part of one: said on its label.
      data: months.map((t, i) => (r.inProgress && i === months.length - 1 ? `${monthShort(t.month)} (to ${dayMonth(r.to).split(' ')[0]})` : monthShort(t.month))),
      axisTick: { show: false }, axisLine: { lineStyle: { color: '#cbd5e1' } }, axisLabel: AXIS,
    },
    yAxis: [
      { type: 'value', name: 'Spent', nameTextStyle: AXIS, axisLabel: { ...AXIS, formatter: (v: number) => (v >= 100000 ? `₹${(v / 100000).toFixed(v % 100000 ? 1 : 0)}L` : rupees(v)) }, splitLine: { lineStyle: { color: '#eef1f5' } } },
      { type: 'value', name: '₹/L', nameTextStyle: AXIS, axisLabel: AXIS, splitLine: { show: false }, scale: true },
    ],
    series: [
      {
        name: 'Spent', type: 'bar', barMaxWidth: 34, data: months.map((t, i) => ({
          value: t.receivedAmount,
          itemStyle: { color: i === months.length - 1 ? '#0f766e' : '#99d5cf', borderRadius: [4, 4, 0, 0] },
        })),
        tooltip: { valueFormatter: (v: number) => rupees(v) },
      },
      { name: 'Rate paid', type: 'line', yAxisIndex: 1, data: months.map(t => t.averageRate), connectNulls: true, symbolSize: 6, lineStyle: { color: '#f59e0b', width: 2 }, itemStyle: { color: '#f59e0b' }, tooltip: { valueFormatter: (v: number) => perLitre(v) } },
    ],
  }
}

function pumpParticulars(l: PumpLine) {
  if (l.kind === 'payment') return [l.mode ?? 'Payment', l.reference ? `ref ${l.reference}` : null].filter(Boolean).join(' · ')
  const what = l.kind === 'lift' ? 'Lifted outside the register' : `Purchase${l.reference ? `, bill ${l.reference}` : ''}`
  const detail = l.litres != null ? `${litres(l.litres)}${l.rate != null ? ` @ ${perLitre(l.rate)}` : ''}${l.estimated ? ' (at list rate)' : ''}` : null
  return [what, detail].filter(Boolean).join(' · ')
}

export default function DieselReportPage({ fuel: propFuel }: { fuel?: FuelType } = {}) {
  const { activeProjectId, user } = useAuthStore()
  const [params, setParams] = useSearchParams()
  const fuel: FuelType = propFuel ?? (params.get('fuel') === 'petrol' ? 'petrol' : 'diesel')
  const fuelCap = fuel === 'petrol' ? 'Petrol' : 'Diesel'
  const otherFuel: FuelType = fuel === 'petrol' ? 'diesel' : 'petrol'
  const otherCap = otherFuel === 'petrol' ? 'Petrol' : 'Diesel'
  const today = siteToday()
  const thisMonth = today.slice(0, 7)
  const asked = params.get('month')
  const month = asked && /^\d{4}-(0[1-9]|1[0-2])$/.test(asked) && asked <= thisMonth ? asked : thisMonth
  const go = (m: string) => setParams(p => { const q = new URLSearchParams(p); q.set('month', m); return q })
  const [editSign, setEditSign] = useState(false)
  const [preparedByOverride, setPreparedByOverride] = useState('')
  const [projectManagerOverride, setProjectManagerOverride] = useState('')

  const project = useQuery({
    queryKey: ['project', activeProjectId],
    queryFn: () => projectsApi.get(activeProjectId!).then(r => r.data as { name?: string; manager?: { name?: string | null; designation?: string | null } | null }),
    enabled: !!activeProjectId,
    staleTime: 10 * 60_000,
  })
  const report = useQuery({
    queryKey: ['fuel-report', fuel, activeProjectId, month],
    queryFn: () => fuelApi.report(activeProjectId!, month, fuel).then(r => r.data),
    enabled: !!activeProjectId,
    // Fetched fresh each time it is opened: an entry corrected on the
    // register a moment ago must be in the PDF.
    staleTime: 0,
    refetchOnMount: 'always',
  })
  const r = report.data

  // The saved PDF is named after the page.
  useEffect(() => {
    const before = document.title
    document.title = `${fuelCap} report ${monthName(month)}${project.data?.name ? ` · ${project.data.name}` : ''}`
    return () => { document.title = before }
  }, [fuelCap, month, project.data?.name])

  const said = useMemo(() => (r ? findings(r) : []), [r])

  const bar = (
    <div className="drp-bar">
      <Link to={`/fleet?view=${fuel}`}><ArrowLeft size={14} /> {fuelCap} register</Link>
      <div className="drp-bar-right">
        <button onClick={() => go(shift(month, -1))} aria-label="Previous month"><CaretLeft size={14} weight="bold" /></button>
        <input type="month" value={month} max={thisMonth} onChange={e => e.target.value && go(e.target.value)} aria-label="Month" />
        <button onClick={() => go(shift(month, 1))} disabled={month >= thisMonth} aria-label="Next month"><CaretRight size={14} weight="bold" /></button>
        {r && (
          <button type="button" onClick={() => setEditSign(s => !s)} aria-expanded={editSign}>
            <PencilSimple size={14} weight="bold" /> Signatories
          </button>
        )}
        <button className="drp-print" onClick={() => window.print()} disabled={!r}><FilePdf size={15} weight="bold" /> Download PDF</button>
      </div>
    </div>
  )

  if (!activeProjectId) return <div className="drp">{bar}<p className="drp-state">Select a project to see its {fuel} report.</p></div>
  if (report.isLoading) return <div className="drp">{bar}<p className="drp-state">Putting {monthName(month)} together…</p></div>
  if (report.isError || !r) {
    return <div className="drp">{bar}<p className="drp-state">The report could not be loaded. <button onClick={() => report.refetch()}>Try again</button></p></div>
  }

  const t = r.summary.totals[fuel]
  const otherTotals = r.summary.totals[otherFuel]
  const stock = r.summary.stock[fuel]
  const last = monthName(r.previousMonth).split(' ')[0]
  // Totals compare with the same days of last month while this one runs.
  const vs = comparedWith(r)
  const span = `${dayMonth(r.from)} – ${dayMonth(r.to)} ${r.to.slice(0, 4)}`
  // Null when any machine's cost is unknown: a partial sum would read as the whole.
  const issuedValue = r.machines.some(m => m.cost == null) ? null : r.machines.reduce((s, m) => s + (m.cost ?? 0), 0)
  // A month of stock checks alone still moves the stock line.
  const hasDaily = r.daily.some(d => d.issued > 0 || d.received > 0) || t.adjusted !== 0
  const hasTrend = r.trend.some(x => x.receivedAmount > 0)
  const pump = r.pump
  const signOff = resolveDieselSignOff(r, user, project.data, {
    preparedBy: preparedByOverride,
    projectManager: projectManagerOverride,
  })
  const preparedDate = `${dayMonth(r.generatedOn)} ${r.generatedOn.slice(0, 4)}`

  return (
    <div className="drp">
      {bar}
      {editSign && (
        <div className="drp-signbar">
          <label>
            <span>Prepared by</span>
            <input
              type="text"
              value={preparedByOverride}
              onChange={e => setPreparedByOverride(e.target.value)}
              placeholder={signOff.preparedByName ?? 'Name of person preparing report'}
            />
          </label>
          <label>
            <span>Project Manager</span>
            <input
              type="text"
              value={projectManagerOverride}
              onChange={e => setProjectManagerOverride(e.target.value)}
              placeholder={signOff.projectManagerName ?? 'Project Manager name'}
            />
          </label>
        </div>
      )}
      <article className="drp-sheet">
        <header className="drp-mast">
          <div className="drp-firm">Khilari Infrastructure Pvt. Ltd. · {fuelCap} register</div>
          <h1>{fuelCap} report, <span>{monthName(r.month)}</span></h1>
          <div className="drp-mast-meta">
            {project.data?.name && <span><b>{project.data.name}</b></span>}
            <span>{span}</span>
            <span>Prepared {dayMonth(r.generatedOn)} {r.generatedOn.slice(0, 4)}</span>
          </div>
          {r.inProgress && <span className="drp-progress">Month to date: figures will move until the month closes</span>}
        </header>

        <div className="drp-body">
          <div className="drp-kpis">
            <Kpi label="Bought" value={litres(t.received)} sub={<>{rupees(t.receivedAmount)}<Delta now={t.receivedAmount} before={r.previous.receivedAmount} label={vs} /></>} />
            <Kpi
              label="Rate paid"
              value={r.rates ? perLitre(r.rates.average) : '—'}
              sub={r.rates ? (r.rates.min !== r.rates.max ? `${perLitre(r.rates.min)} to ${perLitre(r.rates.max)}` : 'one rate all month') : 'nothing bought'}
            />
            <Kpi label="Issued" value={litres(t.issued)} sub={<>worth {rupees(t.issuedCost)}<Delta now={t.issued} before={r.previous.issued} label={vs} /></>} />
            <Kpi
              label={r.inProgress ? 'Stock today' : 'Closing stock'}
              value={litres(stock.closing)}
              sub={r.inProgress && r.summary.cover[fuel].daysOfCover != null ? `about ${Math.round(r.summary.cover[fuel].daysOfCover!)} days at the recent rate` : `from ${litres(stock.opening)} at the start`}
            />
            <Kpi
              label="From hire firms"
              value={rupees(r.recoverable.firmsTotal)}
              sub={r.recoverable.firms.length ? 'to deduct from their hire bills' : `no hired machine took ${fuel}`}
            />
            {fuel === 'diesel' ? (
              <Kpi
                label="Pump advance"
                value={pump ? rupees(pump.closing) : '—'}
                bad={!!pump && pump.closing < 0}
                sub={pump ? (pump.closing < 0 ? 'overdrawn: the pump is giving credit' : `with ${pump.supplier}`) : 'no default supplier'}
              />
            ) : (
              <Kpi
                label="Staff vehicles"
                value={rupees(r.recoverable.staffTotal)}
                sub={r.recoverable.staff.length ? `${litres(r.recoverable.staff.reduce((s, p) => s + p.litres, 0))} allowance this month` : 'none issued'}
              />
            )}
          </div>

          <Section n="01" title="What stands out">
            <ul className="drp-findings">
              {said.map((f, i) => <li key={i} className={`drp-${f.tone}`}>{f.text}</li>)}
            </ul>
          </Section>

          <Section n="02" title="Stock movement" aside={`${fuelCap}, litres`} breakBefore>
            <div className="drp-eq">
              <div className="drp-eq-cell"><span>Opening</span><b>{litres(stock.opening)}</b></div>
              <span className="drp-eq-op">+</span>
              <div className="drp-eq-cell"><span>Bought</span><b>{litres(t.received)}</b></div>
              <span className="drp-eq-op">−</span>
              <div className="drp-eq-cell"><span>Issued</span><b>{litres(t.issued)}</b></div>
              {t.adjusted !== 0 && <>
                <span className="drp-eq-op">{t.adjusted > 0 ? '+' : '−'}</span>
                <div className="drp-eq-cell"><span>Stock checks</span><b>{litres(Math.abs(t.adjusted))}</b></div>
              </>}
              <span className="drp-eq-op">=</span>
              <div className="drp-eq-cell drp-eq-total"><span>{r.inProgress ? 'Today' : 'Closing'}</span><b>{litres(stock.closing)}</b></div>
            </div>
            {hasDaily && (
              <div className="drp-chart">
                <div className="drp-chart-title">Day by day</div>
                <ReactECharts option={dailyOption(r)} style={{ height: 230, width: '100%' }} opts={svg} />
                <div className="drp-legend">
                  <span><i style={{ background: '#0ea5e9' }} />Issued that day</span>
                  <span><i style={{ background: '#0f766e' }} />Stock that night</span>
                  <span><i style={{ background: '#f59e0b', borderRadius: '50%' }} />A delivery</span>
                </div>
              </div>
            )}
            {(otherTotals.received > 0 || otherTotals.issued > 0) && (
              <p className="drp-note">{otherCap}: {litres(otherTotals.received)} bought for {rupees(otherTotals.receivedAmount)}, {litres(otherTotals.issued)} issued, {litres(r.summary.stock[otherFuel].closing)} left.</p>
            )}
          </Section>

          <Section n="03" title="Spend and rates" aside={r.inProgress ? `So far, against ${vs}` : `Against ${last} and the months before`}>
            {hasTrend && (
              <div className="drp-chart">
                <div className="drp-chart-title">Spent on {fuel} each month, and the rate paid</div>
                <ReactECharts option={trendOption(r)} style={{ height: 210, width: '100%' }} opts={svg} />
                <div className="drp-legend">
                  <span><i style={{ background: '#0f766e' }} />Spent this month</span>
                  <span><i style={{ background: '#99d5cf' }} />Earlier months</span>
                  <span><i style={{ background: '#f59e0b' }} />Average rate paid, ₹/L</span>
                </div>
              </div>
            )}
            <div className="drp-table-wrap">
              <table className="drp-table">
                <thead><tr><th>Date</th><th>Bill</th><th>Supplier</th><th className="num">Litres</th><th className="num">Rate</th><th className="num">Amount</th></tr></thead>
                <tbody>
                  {r.purchases.length === 0 && <tr><td colSpan={6}>No {fuel} bought in {monthName(r.month)}.</td></tr>}
                  {r.purchases.map(p => (
                    <tr key={p.id}>
                      <td>{dayMonth(p.date)}</td>
                      <td>{p.billNo ?? '—'}</td>
                      <td>{p.supplier ?? '—'}</td>
                      <td className="num">{litres(p.litres)}</td>
                      <td className="num">{perLitre(p.rate)}</td>
                      <td className="num">{rupees(p.amount, 2)}</td>
                    </tr>
                  ))}
                </tbody>
                {r.purchases.length > 1 && (
                  <tfoot><tr>
                    <td colSpan={3}>{r.purchases.length} purchases</td>
                    <td className="num">{litres(t.received)}</td>
                    <td className="num">{r.rates ? perLitre(r.rates.average) : '—'}</td>
                    <td className="num">{rupees(t.receivedAmount, 2)}</td>
                  </tr></tfoot>
                )}
              </table>
            </div>
            <p className="drp-note">The average rate is weighted by litres. A purchase billed only as an amount is shown at the rate that amount works out to.</p>
          </Section>

          <Section n="04" title="Machines" aside={`${fuelCap} issued, cost and how hard each worked`}>
            <div className="drp-table-wrap">
              <table className="drp-table">
                <thead><tr>
                  <th>Machine</th><th className="num">Litres</th><th className="num">Cost</th><th className="num">Share</th>
                  <th className="num">This month</th><th className="num">{monthShort(r.previousMonth)}</th><th className="num">Cost per hr / km</th>
                </tr></thead>
                <tbody>
                  {r.machines.length === 0 && <tr><td colSpan={7}>No {fuel} issued to machines in {monthName(r.month)}.</td></tr>}
                  {r.machines.map(m => {
                    const worse = m.worseBy != null && m.worseBy > 0.005
                    const better = m.worseBy != null && m.worseBy < -0.005
                    return (
                      <tr key={m.machineId} className={m.flag ? 'drp-row-flag' : undefined}>
                        <td>
                          <b>{m.name}</b>{' '}
                          {m.ownership === 'hired' && <span className="drp-chip drp-chip-hired">Hired{m.ownerName ? `: ${m.ownerName}` : ''}</span>}
                          {m.flag && <span className="drp-chip drp-chip-bad">Burning worse</span>}
                        </td>
                        <td className="num">{litres(m.litres)}</td>
                        <td className="num">{rupees(m.cost)}</td>
                        <td className="num">
                          {m.share != null
                            ? <span className="drp-share"><span className="drp-share-bar"><i style={{ width: `${Math.max(2, m.share * 100)}%` }} /></span>{Math.round(m.share * 100)}%</span>
                            : '—'}
                        </td>
                        <td className="num">
                          <span className={worse ? 'drp-worse' : better ? 'drp-better' : undefined}>{efficiency(m)}</span>
                          {m.worseBy != null && Math.abs(m.worseBy) >= 0.005 && <span className="drp-sub">{pct(m.worseBy)} {worse ? 'worse' : 'better'}</span>}
                        </td>
                        <td className="num">{m.previousRate != null ? efficiency({ rate: m.previousRate, unit: m.unit }) : '—'}</td>
                        <td className="num">{m.costPerUnit != null ? `${rupees(m.costPerUnit)}/${m.unit === 'km/L' ? 'km' : 'hr'}` : '—'}</td>
                      </tr>
                    )
                  })}
                </tbody>
                {r.machines.length > 1 && (
                  <tfoot><tr>
                    <td>{r.machines.length} machines</td>
                    <td className="num">{litres(r.machines.reduce((s, m) => s + m.litres, 0))}</td>
                    <td className="num">{rupees(issuedValue)}</td>
                    <td colSpan={4} />
                  </tr></tfoot>
                )}
              </table>
            </div>
            <p className="drp-note">
              Issues are valued at the average cost of the {fuel} in stock when each was made. Plant is measured in litres an hour,
              vehicles in km a litre, from the meter at each fill or else the logbook's hours and km. A machine using 15% or more
              worse than in {last} is flagged.
            </p>
          </Section>

          <Section n="05" title={`${fuelCap} outside our machines`} aside="Out of our stock, into someone else's">
            <div className="drp-two">
              <div className="drp-card">
                <h3>Hire firms</h3>
                {r.recoverable.firms.length === 0
                  ? <p className="drp-note">No {fuel} went into hired machines.</p>
                  : (
                    <table className="drp-table">
                      <tbody>
                        {r.recoverable.firms.map(f => (
                          <tr key={f.ownerName}>
                            <td>{f.ownerName}<span className="drp-sub">{f.machines.join(', ')}</span></td>
                            <td className="num">{litres(f.litres)}</td>
                            <td className="num">{rupees(f.cost)}</td>
                          </tr>
                        ))}
                      </tbody>
                    </table>
                  )}
                {r.recoverable.firms.length > 0 && <p className="drp-note">{rupees(r.recoverable.firmsTotal)} to deduct from the firms' hire bills for the month.</p>}
              </div>
              <div className="drp-card">
                <h3>Staff allowances{r.recoverable.staffTotal ? `: ${rupees(r.recoverable.staffTotal)}` : ''}</h3>
                {r.recoverable.staff.length === 0
                  ? <p className="drp-note">No {fuel} given for staff vehicles.</p>
                  : (
                    <table className="drp-table">
                      <tbody>
                        {r.recoverable.staff.map(s => (
                          <tr key={s.person}>
                            <td>{s.person}<span className="drp-sub">{s.vehicles.join(', ')} · {s.fills} fill{s.fills === 1 ? '' : 's'}</span></td>
                            <td className="num">{litres(s.litres)}</td>
                            <td className="num">{rupees(s.cost)}</td>
                          </tr>
                        ))}
                      </tbody>
                    </table>
                  )}
              </div>
            </div>
          </Section>

          {pump && (
            <Section n="06" title={`Pump account: ${pump.supplier}`} aside="The advance paid to the pump, and what was drawn on it">
              <div className="drp-two">
                <div className="drp-card">
                  <h3>{monthName(r.month)}</h3>
                  <div className="drp-statement">
                    <span>Advance at the start</span><b className={pump.opening < 0 ? 'drp-neg' : undefined}>{rupees(pump.opening, 2)}</b>
                    <span>Paid in ({pump.payments} payment{pump.payments === 1 ? '' : 's'})</span><b>+ {rupees(pump.paid, 2)}</b>
                    <span>Diesel drawn ({litres(pump.litresTaken)})</span><b>− {rupees(pump.taken, 2)}</b>
                    <span className="t">{r.inProgress ? 'Advance today' : 'Advance at the end'}</span>
                    <b className={`t${pump.closing < 0 ? ' drp-neg' : ''}`}>{rupees(pump.closing, 2)}</b>
                  </div>
                </div>
                <div className="drp-card">
                  <h3>Where that leaves it</h3>
                  <p className="drp-note">
                    {pump.closing < 0
                      ? `The pump is carrying ${rupees(-pump.closing)} of credit. The next payment should clear it before it buys anything.`
                      : pump.balanceLitres != null && pump.daysCovered != null
                        ? `The advance buys about ${litres(pump.balanceLitres)}, roughly ${Math.round(pump.daysCovered)} days at the recent rate of issue.`
                        : `${rupees(pump.closing)} of advance carried into ${monthName(shift(r.month, 1))}.`}
                  </p>
                </div>
              </div>
              <div className="drp-table-wrap">
                <table className="drp-table">
                  <thead><tr><th>Date</th><th>Particulars</th><th className="num">Drawn</th><th className="num">Paid in</th><th className="num">Advance</th></tr></thead>
                  <tbody>
                    {pump.lines.length === 0 && <tr><td colSpan={5}>No payments or purchases this month.</td></tr>}
                    {pump.lines.map(l => (
                      <tr key={l.id}>
                        <td>{dayMonth(l.date)}</td>
                        <td>{pumpParticulars(l)}</td>
                        <td className="num">{l.kind === 'payment' ? '' : rupees(l.amount, 2)}</td>
                        <td className="num">{l.kind === 'payment' ? rupees(l.amount, 2) : ''}</td>
                        <td className={`num${l.balance < 0 ? ' drp-neg' : ''}`}>{rupees(l.balance, 2)}</td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            </Section>
          )}

          {r.summary.warnings.length > 0 && (
            <Section n={pump ? '07' : '06'} title="Gaps in the register" aside="Each affects the figures above">
              <ul className="drp-findings">
                {r.summary.warnings.map((w, i) => <li key={i} className="drp-warn">{gapText(w)}</li>)}
              </ul>
            </Section>
          )}

          <div className="drp-signoff">
            <div className="drp-sig">
              <span className="drp-sig-eyebrow">Prepared by</span>
              <div className="drp-sig-space" aria-hidden="true" />
              <div className="drp-sig-rule" />
              <strong className="drp-sig-name">{signOff.preparedByName ?? 'Site Engineer / Staff'}</strong>
              <span className="drp-sig-meta">
                {[signOff.preparedByTitle, `Prepared ${preparedDate}`].filter(Boolean).join(' · ')}
              </span>
            </div>
            <div className="drp-sig drp-sig-right">
              <span className="drp-sig-eyebrow">Verified &amp; Approved by</span>
              <div className="drp-sig-space" aria-hidden="true" />
              <div className="drp-sig-rule" />
              <strong className="drp-sig-name">{signOff.projectManagerName ?? 'Project Manager'}</strong>
              <span className="drp-sig-meta">
                {signOff.projectManagerName
                  ? `${signOff.projectManagerTitle} · Signature & Date`
                  : 'Project Manager · Signature & Date'}
              </span>
            </div>
          </div>
        </div>

        <footer className="drp-foot">
          <span>Prepared in <b>KIPL ProjectOS</b> · {fuelCap} register, {span}.</span>
          <span>Figures in rupees and litres. Issues at average stock cost.</span>
        </footer>
      </article>
    </div>
  )
}
