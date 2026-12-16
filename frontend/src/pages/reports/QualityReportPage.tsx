import { useEffect, useMemo } from 'react'
import { Link, useSearchParams } from 'react-router-dom'
import { useQuery } from '@tanstack/react-query'
import { ArrowLeft, CaretLeft, CaretRight, FilePdf } from '@phosphor-icons/react'
import { qaApi } from '@/api/qa.api'
import { projectsApi } from '@/api/projects.api'
import { useAuthStore } from '@/store/auth.store'
import { listOf } from '@/lib/listOf'
import { acceptanceGrades, PROJECT_GRADES, type CubeRow, type LabMachine } from '../qa/cubeContract'
import { buildQualityReport, monthBounds, type BreakLine, type InspectionLite, type NcrLite } from './qualityReport'
import { strengthMeter } from '../qa/qaMeters'
import './DieselReport.css'
import './QualityReport.css'

/** Today on site. */
const siteToday = () => new Intl.DateTimeFormat('en-CA', { timeZone: 'Asia/Kolkata' }).format(new Date())
const MONTHS = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December']
const monthName = (m: string) => `${MONTHS[Number(m.slice(5, 7)) - 1]} ${m.slice(0, 4)}`
const dm = (iso: string | null | undefined) => (iso ? `${Number(iso.slice(8, 10))} ${MONTHS[Number(iso.slice(5, 7)) - 1].slice(0, 3)}` : '—')
const dmy = (iso: string | null | undefined) => (iso ? `${dm(iso)} ${iso.slice(0, 4)}` : '—')
function shift(month: string, by: number) {
  const d = new Date(Date.UTC(Number(month.slice(0, 4)), Number(month.slice(5, 7)) - 1 + by, 1))
  return `${d.getUTCFullYear()}-${String(d.getUTCMonth() + 1).padStart(2, '0')}`
}
const f2 = (n: number | null | undefined) => (n == null ? '—' : n.toFixed(2))

function Kpi({ label, value, sub, bad }: { label: string; value: string; sub?: React.ReactNode; bad?: boolean }) {
  return <div className={`drp-kpi${bad ? ' drp-kpi-bad' : ''}`}>
    <span className="drp-kpi-label">{label}</span><span className="drp-kpi-value">{value}</span>{sub && <span className="drp-kpi-sub">{sub}</span>}
  </div>
}

function Section({ n, title, aside, children, breakBefore }: { n: string; title: string; aside?: string; children: React.ReactNode; breakBefore?: boolean }) {
  return <section className={`drp-sec${breakBefore ? ' drp-break' : ''}`}>
    <div className="drp-sec-head"><span className="drp-sec-num">{n}</span><h2>{title}</h2>{aside && <p>{aside}</p>}</div>
    {children}
  </section>
}

/** One break as the book writes it: a row per cube under the set's own cells. */
function BreakRows({ b }: { b: BreakLine }) {
  const lines = b.cubes
  return <>{lines.map((c, i) => (
    <tr key={`${b.id}-${i}`} className={i === lines.length - 1 ? 'qrp-set-end' : undefined}>
      {i === 0 && <>
        <td rowSpan={lines.length} className="qrp-sno">{b.registerNo ?? '—'}</td>
        <td rowSpan={lines.length}>{dm(b.castDate)}</td>
        <td rowSpan={lines.length} className="qrp-loc">{b.location.replace(/-/g, '‑')}<span className="drp-sub">{[b.element, b.sampleCode].filter(Boolean).join(' · ')}</span></td>
        <td rowSpan={lines.length}>{b.grade}</td>
        <td rowSpan={lines.length}>{dm(b.testDate)}{b.calibration && <span className="drp-sub qrp-flag">CTM not verified</span>}</td>
        <td rowSpan={lines.length} className="num">{b.ageDays ?? '—'}</td>
      </>}
      <td className="num">{c.weightG ?? ''}</td>
      <td className="num">{c.densityGcc != null ? c.densityGcc.toFixed(3) : ''}</td>
      <td className="num">{c.loadKn ?? ''}</td>
      <td className="num">{f2(c.strengthNmm2)}</td>
      {i === 0 && <>
        <td rowSpan={lines.length} className="num qrp-avg">{f2(b.average)}</td>
        <td rowSpan={lines.length} className="qrp-sign">
          <span className={b.kipl ? undefined : 'drp-neg'}>KIPL {b.kipl ? '✓' : '✗'}</span><br />
          <span className={b.ueed ? undefined : 'drp-neg'}>UEED {b.ueed ? '✓' : '✗'}</span>
        </td>
        <td rowSpan={lines.length} className="qrp-verdict">{b.verdict ?? ''}</td>
      </>}
    </tr>
  ))}</>
}

/**
 * The month's quality report for UEED (tender Clause 33): cube tests in the
 * register's columns, IS 456 acceptance, the CTM's calibration, NCRs and
 * inspections, findings, and the two signatures. Download PDF prints the
 * A4 sheet, as the diesel report does.
 */
export default function QualityReportPage() {
  const { activeProjectId } = useAuthStore()
  const [params, setParams] = useSearchParams()
  const today = siteToday()
  const thisMonth = today.slice(0, 7)
  const asked = params.get('month')
  const month = asked && /^\d{4}-\d{2}$/.test(asked) && asked <= thisMonth ? asked : thisMonth
  const go = (m: string) => setParams({ month: m }, { replace: true })

  const enabled = !!activeProjectId
  const cubes = useQuery({ queryKey: ['qa-cubes', activeProjectId], queryFn: () => qaApi.cubeTests(activeProjectId!).then(r => r.data), enabled })
  const equipment = useQuery({ queryKey: ['qa-equipment', activeProjectId], queryFn: () => qaApi.equipment(activeProjectId!).then(r => r.data), enabled })
  const ncrs = useQuery({ queryKey: ['qa-ncrs-report', activeProjectId], queryFn: () => qaApi.ncrs({ projectId: activeProjectId, limit: 1000 }).then(r => r.data), enabled })
  const inspections = useQuery({
    queryKey: ['qa-insp-report', activeProjectId, month],
    queryFn: () => qaApi.inspections({ projectId: activeProjectId, fromDate: `${month}-01`, toDate: monthBounds(month, '9999-12-31').to, limit: 1000 }).then(r => r.data),
    enabled,
  })
  const project = useQuery({ queryKey: ['project', activeProjectId], queryFn: () => projectsApi.get(activeProjectId!).then(r => r.data as { name?: string }), enabled, staleTime: 10 * 60_000 })

  const loading = cubes.isLoading || equipment.isLoading || ncrs.isLoading || inspections.isLoading
  const failed = cubes.isError || equipment.isError || ncrs.isError || inspections.isError
  const r = useMemo(() => {
    if (loading || failed || !cubes.data) return null
    return buildQualityReport({
      month, today,
      rows: listOf<CubeRow>(cubes.data), grades: acceptanceGrades(cubes.data),
      machines: listOf<LabMachine>(equipment.data), ncrs: listOf<NcrLite>(ncrs.data), inspections: listOf<InspectionLite>(inspections.data),
      projectGrades: PROJECT_GRADES,
    })
  }, [loading, failed, cubes.data, equipment.data, ncrs.data, inspections.data, month, today])

  useEffect(() => {
    const before = document.title
    document.title = `Quality report ${monthName(month)}${project.data?.name ? ` · ${project.data.name}` : ''}`
    return () => { document.title = before }
  }, [month, project.data?.name])

  const bar = (
    <div className="drp-bar">
      <Link to="/qa"><ArrowLeft size={14} /> Quality (QA)</Link>
      <div className="drp-bar-right">
        <button onClick={() => go(shift(month, -1))} aria-label="Previous month"><CaretLeft size={14} weight="bold" /></button>
        <input type="month" value={month} max={thisMonth} onChange={e => e.target.value && go(e.target.value)} aria-label="Month" />
        <button onClick={() => go(shift(month, 1))} disabled={month >= thisMonth} aria-label="Next month"><CaretRight size={14} weight="bold" /></button>
        <button className="drp-print" onClick={() => window.print()} disabled={!r}><FilePdf size={15} weight="bold" /> Download PDF</button>
      </div>
    </div>
  )

  if (!activeProjectId) return <div className="drp">{bar}<p className="drp-state">Select a project to see its quality report.</p></div>
  if (loading) return <div className="drp">{bar}<p className="drp-state">Putting {monthName(month)} together…</p></div>
  if (failed || !r) return <div className="drp">{bar}<p className="drp-state">The report could not be loaded. <button onClick={() => { void cubes.refetch(); void equipment.refetch(); void ncrs.refetch(); void inspections.refetch() }}>Try again</button></p></div>

  const span = `${dm(r.from)} – ${dmy(r.to)}`
  const ctm = r.ctm.machine
  const current = ctm?.now
  const b28 = r.breaks.filter(b => b.age === '28d')
  const b7 = r.breaks.filter(b => b.age === '7d')

  return (
    <div className="drp">
      {bar}
      <article className="drp-sheet">
        <header className="drp-mast">
          <div className="drp-firm">Khilari Infrastructure Pvt. Ltd. · Quality Assurance · Tender Clause 33</div>
          <h1>Quality report, <span>{monthName(r.month)}</span></h1>
          <div className="drp-mast-meta">
            {project.data?.name && <span><b>{project.data.name}</b></span>}
            <span>{span}</span>
            <span>Prepared {dmy(today)}</span>
          </div>
          {r.inProgress && <span className="drp-progress">Month to date: figures will move until the month closes</span>}
        </header>

        <div className="drp-body">
          <div className="drp-kpis">
            <Kpi label="Cube sets cast" value={String(r.cast.length)} sub={r.cast.length ? [...new Set(r.cast.map(c => c.grade))].join(', ') : 'none this month'} />
            <Kpi label="7-day breaks" value={String(b7.length)} sub={`${b7.filter(b => b.verdict).length} projected below fck`} />
            <Kpi label="28-day breaks" value={String(b28.length)} sub={r.grades.filter(g => g.results28d).map(g => `${g.grade} mean ${f2(g.mean28d)}`).join(' · ') || 'none this month'} />
            <Kpi label="Signed by UEED" value={`${r.signatures.ueed} of ${r.signatures.lines}`} sub={`KIPL ${r.signatures.kipl} of ${r.signatures.lines}`} bad={r.signatures.ueed < r.signatures.lines} />
            <Kpi label="CTM calibration" value={!ctm ? 'Not recorded' : current?.level === 'expired' ? 'Expired' : current?.level === 'none' ? 'None' : `To ${dmy(current?.calibration?.validUntil)}`}
              sub={r.ctm.uncovered ? `${r.ctm.uncovered} break${r.ctm.uncovered === 1 ? '' : 's'} not covered` : 'every break covered'} bad={!ctm || r.ctm.uncovered > 0 || current?.level === 'expired'} />
            <Kpi label="NCRs" value={`${r.ncrs.raised.length} raised`} sub={`${r.ncrs.closed.length} closed · ${r.ncrs.open.length} open`} bad={r.ncrs.open.some(n => n.severity !== 'minor')} />
          </div>

          <Section n="01" title="What stands out">
            <ul className="drp-findings">{r.findings.map((f, i) => <li key={i} className={`drp-${f.tone}`}>{f.text}</li>)}</ul>
          </Section>

          <Section n="02" title="IS 456 acceptance by grade" aside="Groups of four consecutive 28-day results, over the register to date (cl. 16.1, Table 11)">
            <div className="drp-table-wrap">
              <table className="drp-table">
                <thead><tr><th>Grade</th><th className="num">fck</th><th className="num">Group min.</th><th className="num">Each ≥</th><th className="num">28-day this month</th><th className="num">Mean</th><th className="num">Lowest</th><th>Groups to date</th><th>Verdict</th></tr></thead>
                <tbody>
                  {r.grades.map(g => {
                    const a = g.acceptance
                    // Before a grade's first result, the Table 8 limits it will be judged by.
                    const limits = strengthMeter(g.grade, a ?? undefined)
                    return <tr key={g.grade}>
                      <td><b>{g.grade}</b></td>
                      <td className="num">{g.fck}</td>
                      <td className="num">{limits.groupMin}</td>
                      <td className="num">{limits.individualMin}</td>
                      <td className="num">{g.results28d}</td>
                      <td className="num">{f2(g.mean28d)}</td>
                      <td className={`num${a && g.min28d != null && g.min28d < a.individualMin ? ' drp-neg' : ''}`}>{f2(g.min28d)}</td>
                      <td>{a?.groups.length ? a.groups.map(x => `${x.number}: ${x.mean.toFixed(2)}${x.complete ? '' : ` (${x.sampleIds.length} of 4)`}`).join('; ') : 'No 28-day results'}
                        <span className="drp-sub">{a ? (a.sigmaSource === 'established' ? `σ ${a.sigma.toFixed(2)} from ${a.results} results` : `σ ${a.sigma} assumed (Table 8)`) : ''}</span></td>
                      <td className={a?.verdict === 'fails' ? 'drp-neg' : undefined}>{a ? (a.verdict === 'fails' ? 'Does not comply' : a.verdict === 'complies' ? (a.groups.some(x => !x.complete) ? 'Complies so far' : 'Complies') : 'Awaiting four results') : '—'}</td>
                    </tr>
                  })}
                </tbody>
              </table>
            </div>
          </Section>

          <Section n="03" title="Cube test register" aside="150 mm cubes: density = weight ÷ 3375 cm³, strength = load ÷ 22.5">
            {r.breaks.length === 0 ? <p className="drp-note">No cubes were crushed this month.</p> : (
              <div className="drp-table-wrap">
                <table className="drp-table qrp-register">
                  <thead><tr>
                    <th>S.No</th><th>Cast</th><th>Location</th><th>Grade</th><th>Tested</th><th className="num">Age</th>
                    <th className="num">Wt (g)</th><th className="num">Density</th><th className="num">Load (kN)</th><th className="num">N/mm²</th><th className="num">Avg</th>
                    <th>Signed</th><th>Result</th>
                  </tr></thead>
                  <tbody>{r.breaks.map(b => <BreakRows key={b.id} b={b} />)}</tbody>
                </table>
              </div>
            )}
            {r.cast.length > 0 && <p className="drp-note">Cast this month: {r.cast.map(c => `${c.registerNo != null ? `S.No ${c.registerNo}` : c.sampleCode} (${c.grade}, ${c.pourLocation}, ${dm(c.castDate)})`).join('; ')}.</p>}
          </Section>

          <Section n="04" title="Compression testing machine" aside="IS 516: strengths are only as good as the machine's calibration">
            {!ctm ? <p className="drp-note">The CTM is not in the lab register. Enter its make, capacity and calibration certificate under Quality → Concrete Cubes → CTM & calibration.</p> : (
              <div className="drp-two">
                <div className="drp-card">
                  <h3>{ctm.name}</h3>
                  <p className="drp-note">{[[ctm.make, ctm.model].filter(Boolean).join(' '), ctm.serialNo ? `serial ${ctm.serialNo}` : null, ctm.capacityKn ? `${Number(ctm.capacityKn)} kN` : null, ctm.location].filter(Boolean).join(' · ') || 'Details not entered'}</p>
                </div>
                <div className="drp-card">
                  <h3>Calibration</h3>
                  <p className="drp-note">{ctm.calibrations.length === 0 ? 'None recorded.' : ctm.calibrations.map(c => `${dmy(c.calibratedOn)} to ${dmy(c.validUntil)}${c.agency ? `, ${c.agency}` : ''}${c.certificateNo ? `, cert. ${c.certificateNo}` : ''}`).join('; ')}</p>
                </div>
              </div>
            )}
          </Section>

          <Section n="05" title="Non-conformance reports">
            {r.ncrs.raised.length + r.ncrs.closed.length + r.ncrs.open.length === 0 ? <p className="drp-note">No NCRs raised, closed or open.</p> : (
              <div className="drp-table-wrap">
                <table className="drp-table">
                  <thead><tr><th>NCR</th><th>Raised</th><th>Work item</th><th>Severity</th><th>Status</th><th>Closed</th></tr></thead>
                  <tbody>
                    {[...new Map([...r.ncrs.raised, ...r.ncrs.closed, ...r.ncrs.open].map(n => [n.id, n])).values()].map(n => (
                      <tr key={n.id}><td><b>{n.ncrNo}</b></td><td>{dmy(n.date)}</td><td>{n.workItem}{n.location ? <span className="drp-sub">{n.location}</span> : null}</td>
                        <td className={n.severity !== 'minor' ? 'drp-neg' : undefined}>{n.severity}</td><td>{n.status.replace('_', ' ')}</td><td>{n.closedDate ? dmy(n.closedDate) : '—'}</td></tr>
                    ))}
                  </tbody>
                </table>
              </div>
            )}
          </Section>

          <Section n="06" title="Inspections" aside={`${r.inspections.list.length} this month: ${r.inspections.passed} passed, ${r.inspections.failed} failed${r.inspections.other ? `, ${r.inspections.other} other` : ''}`}>
            {r.inspections.list.length === 0 ? <p className="drp-note">No QA inspections recorded this month.</p> : (
              <div className="drp-table-wrap">
                <table className="drp-table">
                  <thead><tr><th>Date</th><th>Work item</th><th>Location</th><th className="num">Pass</th><th className="num">Fail</th><th>Result</th></tr></thead>
                  <tbody>{r.inspections.list.map(i => (
                    <tr key={i.id}><td>{dmy(i.date)}</td><td>{i.workItem}</td><td>{i.location || '—'}</td><td className="num">{i.passCount ?? 0}</td><td className="num">{i.failCount ?? 0}</td>
                      <td className={i.overallResult === 'failed' ? 'drp-neg' : undefined}>{i.overallResult}{i.ncrRaised ? ' · NCR' : ''}</td></tr>
                  ))}</tbody>
                </table>
              </div>
            )}
          </Section>

          {r.due.length > 0 && (
            <Section n="07" title="Breaks still owed" aside={`As of ${dmy(r.to)}`}>
              <div className="drp-table-wrap">
                <table className="drp-table">
                  <thead><tr><th>S.No</th><th>Location</th><th>Grade</th><th>Break</th><th>Due</th></tr></thead>
                  <tbody>{r.due.map(d => (
                    <tr key={`${d.row.id}-${d.age}`}><td>{d.row.registerNo ?? d.row.sampleCode}</td><td>{d.row.pourLocation}</td><td>{d.row.grade}</td><td>{d.age === '7d' ? '7-day' : '28-day'}</td>
                      <td className={d.overdue ? 'drp-neg' : undefined}>{dmy(d.date)}{d.overdue ? ' (overdue)' : ''}</td></tr>
                  ))}</tbody>
                </table>
              </div>
            </Section>
          )}

          <section className="qrp-signs" aria-label="Signatures">
            <p className="drp-note">Submitted in two copies, signed by the contractor's and UEED's representatives (tender Clause 33.1(h)).</p>
            <div className="qrp-sign-grid">
              {['For KIPL: QA Engineer', 'For KIPL: Project Manager', 'For UEED: Engineer-in-Charge'].map(who => (
                <div key={who} className="qrp-sign-box"><div className="qrp-sign-line" /><span>{who}</span><small>Name, signature and date</small></div>
              ))}
            </div>
          </section>
        </div>

        <footer className="drp-foot">
          <span>Prepared in <b>KIPL ProjectOS</b> · Concrete cube register, {span}.</span>
          <span>IS 456:2000 (as amended), IS 516. Strengths in N/mm².</span>
        </footer>
      </article>
    </div>
  )
}
