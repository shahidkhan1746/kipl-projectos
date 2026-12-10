import { useEffect, useMemo } from 'react'
import { Link } from 'react-router-dom'
import { useQuery } from '@tanstack/react-query'
import ReactECharts from 'echarts-for-react'
import { ArrowLeft, FilePdf } from '@phosphor-icons/react'
import { vscApi, type VscDailyLog } from '@/api/vsc.api'
import { projectsApi } from '@/api/projects.api'
import { useAuthStore } from '@/store/auth.store'
import { ColumnMap, MapLegend } from '../vsc/VscCharts'
import { PARTY_COLOURS, SHIFT_COLOURS, dailyOption, loadCurveOption, progressOption } from '../vsc/vscChartOptions'
import {
  CAUSE_LABEL, EVENT_KIND_LABEL, EVENT_STATUS_LABEL, ORG_LABEL, PARTY_LABEL, TEST_STATUS_LABEL,
  count, findings, longDate, metres, pct, period, plural, siteTime,
} from '../vsc/vscText'
// The A4 sheet is the diesel report's, so every KIPL report prints the same way.
import './DieselReport.css'
import './VscReport.css'

const svg = { renderer: 'svg' as const }
const siteToday = () => new Intl.DateTimeFormat('en-CA', { timeZone: 'Asia/Kolkata' }).format(new Date())

function Kpi({ label, value, sub, bad }: { label: string; value: string; sub?: string; bad?: boolean }) {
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
      <div className="drp-sec-head"><span className="drp-sec-num">{n}</span><h2>{title}</h2>{aside && <p>{aside}</p>}</div>
      {children}
    </section>
  )
}

export default function VscReportPage() {
  const { activeProjectId } = useAuthStore()
  const reg = useQuery({
    queryKey: ['vsc', activeProjectId],
    queryFn: () => vscApi.register(activeProjectId!).then(r => r.data),
    enabled: !!activeProjectId,
    // Fresh each time it is opened: a sheet entered a moment ago belongs in the PDF.
    staleTime: 0,
    refetchOnMount: 'always',
  })
  const cols = useQuery({
    queryKey: ['vsc-columns', activeProjectId],
    queryFn: () => vscApi.columns(activeProjectId!).then(r => r.data),
    enabled: !!activeProjectId,
    staleTime: 0,
    refetchOnMount: 'always',
  })
  const project = useQuery({
    queryKey: ['project', activeProjectId],
    queryFn: () => projectsApi.get(activeProjectId!).then(r => r.data as { name?: string }),
    enabled: !!activeProjectId,
    staleTime: 10 * 60_000,
  })
  useEffect(() => { document.title = 'VSC completion record · KIPL' }, [])
  const data = reg.data
  const byDate = useMemo(() => new Map((data?.daily ?? []).map(l => [l.workDate, l])), [data])

  const bar = (
    <div className="drp-bar">
      <Link to="/vsc"><ArrowLeft size={14} />VSC register</Link>
      <div className="drp-bar-right">
        <button type="button" className="drp-print" onClick={() => window.print()} disabled={!data?.summary || !cols.data}><FilePdf size={15} />Save as PDF</button>
      </div>
    </div>
  )
  if (!activeProjectId) return <div className="drp">{bar}<p className="drp-state">Choose a project first.</p></div>
  if (reg.isLoading || cols.isLoading) return <div className="drp">{bar}<p className="drp-state">Putting the record together…</p></div>
  if (reg.isError || !data) return <div className="drp">{bar}<p className="drp-state">The VSC register could not be reached. Try again.</p></div>
  if (!data.work || !data.summary) return <div className="drp">{bar}<p className="drp-state">No vibro stone column work is recorded for this project.</p></div>

  const { work: w, summary: s } = data
  const tests = data.tests ?? []
  const events = data.events ?? []
  const f = findings(s, events)
  const last = s.dates.completedOn ?? s.dates.lastReport

  return (
    <div className="drp">
      {bar}
      <article className="drp-sheet">
        <header className="drp-mast">
          <div className="drp-firm">Khilari Infrastructure Pvt. Ltd. · {project.data?.name ?? 'Project'}</div>
          <h1>Vibro stone columns: <span>the completion record</span></h1>
          <div className="drp-mast-meta">
            <span>Contractor <b>{w.contractor ?? '—'}</b></span>
            <span>Scope <b>{count(w.scopeColumns)} columns, {metres(w.scopeMetres, 0)}</b></span>
            <span>Production <b>{longDate(s.dates.startedOn)} – {longDate(last)}</b></span>
            <span>Printed <b>{longDate(siteToday())}</b></span>
          </div>
        </header>

        <div className="drp-body">
          <div className="drp-kpis">
            <Kpi label="Columns done" value={`${count(s.done.columns)} / ${count(s.scope.columns)}`} sub={`${count(s.done.reportedColumns)} reported, ${count(s.done.unreportedColumns)} not`} />
            <Kpi label="Length" value={metres(s.done.nominalMetres)} sub={s.columns.measured ? `${count(s.columns.measured)} measured` : 'Nominal: not measured'} bad={s.columns.measured === 0} />
            <Kpi label="Calendar days" value={String(s.dates.calendarDays)} sub={`${s.dates.reports} daily reports`} />
            <Kpi label="Pace" value={`${s.pace.average ?? '—'} / day`} sub={`Typical full day ${s.pace.typical ?? '—'}`} />
            <Kpi label="Night shift" value={pct(s.shifts.nightShare)} sub={`${count(s.shifts.night)} of ${count(s.shifts.night + s.shifts.day)}`} />
            <Kpi label="Load tests" value={`${s.tests.group.withResults + s.tests.single.withResults} / ${s.scope.groupTests + s.scope.singleTests}`} sub="with readings on record" bad={s.tests.group.withResults + s.tests.single.withResults < s.scope.groupTests + s.scope.singleTests} />
          </div>

          <Section n="01" title="What the record shows">
            <ul className="drp-findings">{f.map((x, i) => <li key={i} className={x.tone === 'good' ? 'drp-good' : x.tone === 'warn' ? 'drp-warn' : x.tone === 'bad' ? 'drp-bad' : undefined}>{x.text}</li>)}</ul>
            <p className="drp-note">
              Source: the KIPL–Keller VSC coordination group (Keller's morning reports for the day before, evening shift counts, KIPL's instructions), the coordinate sheet Keller shared on 6 Aug 2026, and the trial-column report of 10 Jul 2026.
              {w.completionNote ? ` ${w.completionNote}` : ''}
            </p>
          </Section>

          <Section n="02" title="Progress" aside={`${count(s.done.columns)} of ${count(s.scope.columns)} columns`}>
            <div className="drp-chart">
              <div className="drp-chart-title">Columns done against the scope</div>
              <ReactECharts option={progressOption(s)} opts={svg} style={{ height: 210 }} notMerge />
              <div className="drp-legend"><span><i style={{ background: '#0f766e' }} />From the daily reports</span><span><i style={{ background: '#d97706' }} />Across days with no report</span></div>
            </div>
            <div className="drp-chart">
              <div className="drp-chart-title">Columns each day, by shift</div>
              <ReactECharts option={dailyOption(s)} opts={svg} style={{ height: 200 }} notMerge />
              <div className="drp-legend">
                <span><i style={{ background: SHIFT_COLOURS.day }} />Day shift</span><span><i style={{ background: SHIFT_COLOURS.night }} />Night shift</span>
                <span><i style={{ background: 'rgba(217,119,6,.28)', outline: '1px dashed #d97706' }} />No report: the stretch's total spread over its days</span>
                <span><i style={{ background: PARTY_COLOURS.kipl }} />Low: KIPL</span><span><i style={{ background: PARTY_COLOURS.keller }} />Low: Keller</span><span><i style={{ background: PARTY_COLOURS.neutral }} />Low: neither</span>
              </div>
            </div>
          </Section>

          <Section n="03" title="Days lost, and who to" aside={`Against a typical full day of ${s.pace.typical ?? '—'} columns`}>
            <div className="drp-table-wrap">
              <table className="drp-table">
                <thead><tr><th>Cause</th><th>Days</th><th className="num">Columns done</th><th className="num">Short by about</th></tr></thead>
                <tbody>{s.causes.map(c => (
                  <tr key={c.cause}><td>{CAUSE_LABEL[c.cause]}</td><td>{c.dates.map(d => longDate(d, false)).join(', ')}</td><td className="num">{count(c.columns)}</td><td className="num">{count(c.shortfall)}</td></tr>
                ))}</tbody>
              </table>
            </div>
            <div className="vrp-parties">
              {s.parties.map(p => (
                <div key={p.party} className="drp-card"><h3><i style={{ background: PARTY_COLOURS[p.party] }} />{PARTY_LABEL[p.party]}</h3><span>{plural(p.days, 'day')} · about {count(p.shortfall)} columns</span></div>
              ))}
            </div>
            <p className="drp-note">Who a day is put down to is a judgement recorded in the register, not something the reports settle. "Not decided" days (working platform, days without a reason) wait on the contract's split of scope.</p>
          </Section>

          <Section n="04" title="The columns" aside={`${count(s.columns.dated)} dated · ${count(s.columns.undated)} with no date`}>
            {cols.data && <div className="vrp-map"><ColumnMap columns={cols.data} from={s.dates.startedOn} to={last} print /></div>}
            <MapLegend from={s.dates.startedOn} to={last} undated={s.columns.undated} measured={s.columns.measured} />
            <p className="drp-note">
              Each column at its surveyed position, north up, coloured by the date of the daily report that first names it. Columns never named in a report are drawn open.
              Trial columns T1–T7 ({longDate(s.dates.trialsOn)}, trial area): {metres(s.columns.trialMetres, 2)} measured.
            </p>
          </Section>

          <Section n="05" title="Load tests" aside={`${s.scope.groupTests} group, ${s.scope.singleTests} single in the scope`}>
            <div className="drp-table-wrap">
              <table className="drp-table">
                <thead><tr><th>Test</th><th>Dates</th><th className="num">Design load</th><th className="num">Settlement</th><th>Sheet signed</th><th>Status</th></tr></thead>
                <tbody>{tests.map(t => (
                  <tr key={t.id}>
                    <td><b>{t.code}</b><span className="drp-sub">{t.kind === 'group' ? 'Group plate' : 'Single column'}</span></td>
                    <td>{t.startedAt ? siteTime(t.startedAt) : '—'}<span className="drp-sub">{t.completedOn ? `Done ${longDate(t.completedOn)}` : 'No date'}</span></td>
                    <td className="num">{t.designLoadT != null ? `${t.designLoadT} t` : '—'}</td>
                    <td className="num">{t.maxSettlementMm != null ? `${t.maxSettlementMm} mm` : '—'}{t.netSettlementMm != null && <span className="drp-sub">net {t.netSettlementMm} mm</span>}</td>
                    <td>{t.signatures ? ['keller', 'kipl', 'ueed'].map(k => `${k === 'kipl' ? 'KIPL' : k === 'ueed' ? 'UEED' : 'Keller'} ${t.signatures![k as 'kipl'] === true ? '✓' : t.signatures![k as 'kipl'] === false ? '✗' : '?'}`).join(' · ') : 'Not seen'}</td>
                    <td><span className={`drp-chip${t.status === 'results' ? '' : ' drp-chip-bad'}`}>{TEST_STATUS_LABEL[t.status]}</span></td>
                  </tr>
                ))}</tbody>
              </table>
            </div>
            <div className="drp-two">
              {tests.filter(t => t.stages.length > 1).map(t => (
                <div key={t.id} className="drp-chart">
                  <div className="drp-chart-title">{t.code}: settlement under load</div>
                  <ReactECharts option={loadCurveOption(t)} opts={svg} style={{ height: 170 }} notMerge />
                </div>
              ))}
            </div>
            {tests.filter(t => t.resultNote).map(t => <p key={t.id} className="drp-note"><b>{t.code}.</b> {t.resultNote}</p>)}
          </Section>

          <Section n="06" title="Instructions, notices and incidents" aside={`${events.filter(e => e.status === 'open').length} still open`}>
            <div className="drp-table-wrap">
              <table className="drp-table vrp-events">
                <thead><tr><th>When (IST)</th><th>What</th><th>Raised by</th><th>Status</th></tr></thead>
                <tbody>{events.map(e => (
                  <tr key={e.id} className={e.status === 'open' ? 'drp-row-flag' : undefined}>
                    <td>{siteTime(e.occurredAt)}</td>
                    <td><b>{e.title}</b> <span className="drp-chip">{EVENT_KIND_LABEL[e.kind] ?? e.kind}</span>{e.detail && <span className="drp-sub">{e.detail}</span>}{e.followUp && <span className="drp-sub"><b>Follow-up:</b> {e.followUp}</span>}</td>
                    <td>{e.raisedBy ? ORG_LABEL[e.raisedBy] ?? e.raisedBy : '—'}{e.party && <span className="drp-sub">Put down to {PARTY_LABEL[e.party]}</span>}</td>
                    <td>{EVENT_STATUS_LABEL[e.status]}</td>
                  </tr>
                ))}</tbody>
              </table>
            </div>
          </Section>

          <Section n="07" title="Gaps in the record" aside="What only the signed sheets can settle">
            <ul className="drp-findings">{s.checks.map((c, i) => <li key={i} className="drp-warn">{c}</li>)}</ul>
            {s.columns.undatedRanges.length > 0 && <p className="drp-note"><b>Columns with no date:</b> {s.columns.undatedRanges.join(', ')}.</p>}
            {s.dates.silentDays.length > 0 && <p className="drp-note"><b>Days with no report and no columns:</b> {s.dates.silentDays.map(d => longDate(d, false)).join(', ')}.</p>}
          </Section>

          <Section n="A" title="Appendix: every day" aside={`${s.dates.reports} reports, ${s.dates.notices} notices`} breakBefore>
            <div className="drp-table-wrap">
              <table className="drp-table vrp-days">
                <thead><tr><th>Date</th><th className="num">Day</th><th className="num">Night</th><th className="num">Total</th><th className="num">Running</th><th>Note</th></tr></thead>
                <tbody>{s.days.map(d => {
                  const l: VscDailyLog | undefined = byDate.get(d.date)
                  return (
                    <tr key={d.date} className={d.unreported ? 'vrp-gap' : undefined}>
                      <td>{longDate(d.date)}</td>
                      <td className="num">{l ? l.dayCols : ''}</td><td className="num">{l ? l.nightCols : ''}</td>
                      <td className="num">{l ? <b>{l.dayCols + l.nightCols}</b> : ''}</td>
                      <td className="num">{d.cumulative != null ? count(d.cumulative) : ''}</td>
                      <td>
                        {!l && (d.unreported ? 'No report (columns done)' : 'No report, no columns')}
                        {l?.entryKind === 'notice' && 'Notice: no VSC work. '}
                        {l?.cause && `${CAUSE_LABEL[l.cause]} (${PARTY_LABEL[l.party ?? 'unassigned']}). `}
                        {l && l.corrections.length > 0 && <span className="drp-sub">{plural(l.corrections.length, 'correction')} read into the report</span>}
                      </td>
                    </tr>
                  )
                })}</tbody>
              </table>
            </div>
            {s.unreported.length > 0 && <p className="drp-note">Shaded: {s.unreported.map(p => `${p.columns} columns ${period(p.from, p.to)}`).join('; ')}, worked out from the running totals.</p>}
          </Section>
        </div>

        <footer className="drp-foot">
          <span>KIPL ProjectOS · VSC register · {w.name}</span>
          <span>Times are site time (IST). Lengths are nominal unless entered from the signed sheets.</span>
        </footer>
      </article>
    </div>
  )
}
