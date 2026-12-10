import { useMemo, useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query'
import ReactECharts from 'echarts-for-react'
import {
  ArrowsClockwise, CaretDown, CaretRight, ChartLineUp, Circle, ClipboardText, FilePdf, Flask, MapTrifold, MagnifyingGlass,
  PencilSimple, Sparkle, Table, UploadSimple, Warning,
} from '@phosphor-icons/react'
import { Modal } from '@/components/ui/Modal'
import { toast } from '@/lib/notify'
import { useAuthStore } from '@/store/auth.store'
import {
  vscApi, type MeasurementResult, type VscCause, type VscColumn, type VscDailyLog, type VscEvent, type VscEventStatus,
  type VscLoadTest, type VscParty, type VscRegister, type VscStage, type VscSummary,
} from '@/api/vsc.api'
import { ColumnMap, MapLegend } from './VscCharts'
import { PARTY_COLOURS, SHIFT_COLOURS, dailyOption, loadCurveOption, progressOption, type MapFilter } from './vscChartOptions'
import {
  CAUSES, CAUSE_LABEL, EVENT_KIND_LABEL, EVENT_STATUS_LABEL, ORG_LABEL, PARTIES, PARTY_LABEL, SHEET_TEMPLATE, TEST_STATUS_LABEL,
  count, longDate, metres, parseSheet, pct, period, plural, siteTime,
} from './vscText'
import './VscPage.css'

const MANAGE = ['super_admin', 'admin', 'project_manager', 'engineer', 'qa_engineer']
const svg = { renderer: 'svg' as const }

type Tab = 'overview' | 'map' | 'daily' | 'tests' | 'events' | 'gaps'
const TABS: { id: Tab; label: string; icon: typeof Table }[] = [
  { id: 'overview', label: 'Overview', icon: ChartLineUp },
  { id: 'map', label: 'Column map', icon: MapTrifold },
  { id: 'daily', label: 'Daily log', icon: Table },
  { id: 'tests', label: 'Load tests', icon: Flask },
  { id: 'events', label: 'Instructions & incidents', icon: ClipboardText },
  { id: 'gaps', label: 'Gaps in the record', icon: Warning },
]

function message(error: unknown, fallback = 'The VSC register could not be reached. Try again.') {
  const e = error as { response?: { data?: { message?: string | string[] } } }
  const m = e?.response?.data?.message
  return Array.isArray(m) ? m.join('. ') : m || fallback
}

const numOrNull = (v: string) => (v.trim() === '' ? null : Number(v))

export default function VscPage() {
  const { activeProjectId, user } = useAuthStore()
  const role = user?.role ?? ''
  const canManage = MANAGE.includes(role)
  const navigate = useNavigate()
  const qc = useQueryClient()
  const [tab, setTab] = useState<Tab>('overview')
  const [editDay, setEditDay] = useState<VscDailyLog | null>(null)
  const [editEvent, setEditEvent] = useState<VscEvent | null>(null)
  const [editTest, setEditTest] = useState<VscLoadTest | null>(null)
  const [importing, setImporting] = useState(false)

  const reg = useQuery({
    queryKey: ['vsc', activeProjectId],
    queryFn: () => vscApi.register(activeProjectId!).then(r => r.data),
    enabled: !!activeProjectId,
  })
  const needColumns = tab === 'map' || tab === 'gaps'
  const cols = useQuery({
    queryKey: ['vsc-columns', activeProjectId],
    queryFn: () => vscApi.columns(activeProjectId!).then(r => r.data),
    enabled: !!activeProjectId && needColumns,
  })
  const refresh = () => {
    qc.invalidateQueries({ queryKey: ['vsc', activeProjectId] })
    qc.invalidateQueries({ queryKey: ['vsc-columns', activeProjectId] })
  }
  const reindex = useMutation({
    mutationFn: () => vscApi.reindex(activeProjectId!),
    onSuccess: () => toast.success('Sent to the AI vault. It indexes in the background; give it a minute.'),
    onError: e => toast.error(message(e)),
  })

  if (!activeProjectId) return <div className="vsc"><p className="vsc-state">Choose a project first.</p></div>
  if (reg.isLoading) return <div className="vsc"><div className="vsc-hero vsc-hero-loading"><span className="vsc-spinner" />Loading the VSC register…</div></div>
  if (reg.isError) return <div className="vsc"><p className="vsc-state vsc-state-bad">{message(reg.error)}</p></div>
  const data = reg.data as VscRegister
  if (!data.work || !data.summary) return <div className="vsc"><p className="vsc-state">No vibro stone column work is recorded for this project.</p></div>
  const { work, summary: s } = data

  return (
    <div className="vsc">
      <Hero data={data} s={s} />
      <div className="vsc-toolbar">
        <nav className="vsc-tabs" aria-label="VSC register">
          {TABS.map(t => (
            <button key={t.id} type="button" className={tab === t.id ? 'on' : ''} aria-current={tab === t.id ? 'page' : undefined} onClick={() => setTab(t.id)}>
              <t.icon size={15} weight={tab === t.id ? 'fill' : 'regular'} />{t.label}
              {t.id === 'gaps' && s.checks.length > 0 && <span className="vsc-tab-count">{s.checks.length}</span>}
            </button>
          ))}
        </nav>
        <div className="vsc-actions">
          {canManage && <button type="button" onClick={() => setImporting(true)}><UploadSimple size={15} />Enter signed sheets</button>}
          {canManage && (
            <button type="button" onClick={() => reindex.mutate()} disabled={reindex.isPending} title="Re-send this register to the AI assistant's knowledge vault">
              <Sparkle size={15} />{reindex.isPending ? 'Sending…' : 'Update AI vault'}
            </button>
          )}
          <button type="button" className="vsc-primary" onClick={() => navigate('/reports/vsc')}><FilePdf size={15} />Report (PDF)</button>
        </div>
      </div>

      {tab === 'overview' && <Overview s={s} />}
      {tab === 'map' && <MapTab columns={cols.data} loading={cols.isLoading} error={cols.isError ? message(cols.error) : null} s={s} work={work} />}
      {tab === 'daily' && <DailyTab logs={data.daily ?? []} s={s} canManage={canManage} onEdit={setEditDay} nominal={work.nominalLengthM} />}
      {tab === 'tests' && <TestsTab tests={data.tests ?? []} canManage={canManage} onEdit={setEditTest} />}
      {tab === 'events' && <EventsTab events={data.events ?? []} canManage={canManage} onEdit={setEditEvent} />}
      {tab === 'gaps' && <GapsTab s={s} columns={cols.data} logs={data.daily ?? []} />}

      {editDay && <DayForm log={editDay} projectId={activeProjectId} onClose={() => setEditDay(null)} onSaved={() => { setEditDay(null); refresh() }} />}
      {editEvent && <EventForm ev={editEvent} projectId={activeProjectId} onClose={() => setEditEvent(null)} onSaved={() => { setEditEvent(null); refresh() }} />}
      {editTest && <TestForm test={editTest} projectId={activeProjectId} onClose={() => setEditTest(null)} onSaved={() => { setEditTest(null); refresh() }} />}
      {importing && <SheetImport projectId={activeProjectId} onClose={() => setImporting(false)} onSaved={() => { setImporting(false); refresh() }} />}
    </div>
  )
}

// ── Hero ───────────────────────────────────────────────────────────────────

function Stat({ label, value, sub, tone }: { label: string; value: string; sub?: string; tone?: 'warn' | 'good' }) {
  return (
    <div className={`vsc-stat${tone ? ` vsc-stat-${tone}` : ''}`}>
      <span className="vsc-stat-label">{label}</span>
      <span className="vsc-stat-value">{value}</span>
      {sub && <span className="vsc-stat-sub">{sub}</span>}
    </div>
  )
}

function Hero({ data, s }: { data: VscRegister; s: VscSummary }) {
  const w = data.work!
  const testsDone = s.tests.group.done + s.tests.single.done
  const testsScope = s.tests.group.scope + s.tests.single.scope
  return (
    <section className="vsc-hero">
      <div className="vsc-hero-head">
        <span className="vsc-eyebrow">Ground improvement · vibro stone columns</span>
        <h2>{w.contractor ?? 'VSC works'}</h2>
        <p>
          {count(w.scopeColumns)} columns of {w.diameterMm ?? '—'} mm, nominal {w.nominalLengthM} m below cut-off level {w.cutOffLevel?.toFixed(3) ?? '—'}, {w.method?.toLowerCase() ?? 'method not recorded'}.
          {' '}Trials {longDate(s.dates.trialsOn)}; production {longDate(s.dates.startedOn)} to {longDate(s.dates.completedOn)}.
        </p>
      </div>
      <div className="vsc-progress" aria-label={`${s.done.percent}% of columns done`}>
        <div className="vsc-progress-bar">
          <i style={{ width: `${Math.min(100, (s.done.reportedColumns / s.scope.columns) * 100)}%` }} className="vsc-progress-reported" />
          <i style={{ width: `${Math.min(100, (s.done.unreportedColumns / s.scope.columns) * 100)}%` }} className="vsc-progress-unreported" />
        </div>
        <div className="vsc-progress-key">
          <span><i className="vsc-key-reported" />Reported day by day: {count(s.done.reportedColumns)}</span>
          <span><i className="vsc-key-unreported" />Done on days with no report: {count(s.done.unreportedColumns)}</span>
        </div>
      </div>
      <div className="vsc-stats">
        <Stat label="Columns done" value={`${count(s.done.columns)} / ${count(s.scope.columns)}`} sub={s.done.complete ? 'Complete' : `${s.done.percent}%`} tone={s.done.complete ? 'good' : undefined} />
        <Stat label="Length" value={metres(s.done.nominalMetres)} sub={s.columns.measured ? `${count(s.columns.measured)} measured: ${metres(s.columns.measuredMetres, 2)}` : 'Nominal: none measured yet'} tone={s.columns.measured < s.columns.total ? 'warn' : 'good'} />
        <Stat label="Pace" value={`${s.pace.average ?? '—'} a day`} sub={`Typical full day ${s.pace.typical ?? '—'}; best ${s.pace.best ? `${s.pace.best.total} on ${longDate(s.pace.best.date, false)}` : '—'}`} />
        <Stat label="Night shift" value={pct(s.shifts.nightShare)} sub={`${count(s.shifts.night)} night, ${count(s.shifts.day)} day`} />
        <Stat label="Daily reports" value={`${s.dates.reports} of ${s.dates.calendarDays} days`} sub={`${s.dates.notices} no-work notices; ${s.dates.silentDays.length} silent days`} tone={s.done.unreportedColumns ? 'warn' : undefined} />
        <Stat label="Load tests" value={`${testsDone} / ${testsScope}`} sub={`${s.tests.group.withResults + s.tests.single.withResults} with readings on record`} tone={testsDone < testsScope ? 'warn' : undefined} />
      </div>
    </section>
  )
}

// ── Overview ───────────────────────────────────────────────────────────────

function Overview({ s }: { s: VscSummary }) {
  return (
    <div className="vsc-grid">
      <section className="vsc-card vsc-span">
        <header><h3>Progress against scope</h3><p>Solid where daily reports give the running total; dashed across days nobody reported.</p></header>
        <ReactECharts option={progressOption(s)} opts={svg} style={{ height: 260 }} notMerge />
      </section>
      <section className="vsc-card vsc-span">
        <header>
          <h3>Columns each day</h3>
          <div className="vsc-legend">
            <span><i style={{ background: SHIFT_COLOURS.day }} />Day shift</span>
            <span><i style={{ background: SHIFT_COLOURS.night }} />Night shift</span>
            <span><i style={{ background: 'rgba(217,119,6,.28)', outline: '1px dashed #d97706' }} />No report (total spread over the days)</span>
            <span><i className="vsc-tri" style={{ borderTopColor: PARTY_COLOURS.kipl }} />Low day: KIPL</span>
            <span><i className="vsc-tri" style={{ borderTopColor: PARTY_COLOURS.keller }} />Keller</span>
            <span><i className="vsc-tri" style={{ borderTopColor: PARTY_COLOURS.neutral }} />Neither</span>
            <span><i className="vsc-tri" style={{ borderTopColor: PARTY_COLOURS.unassigned }} />Not decided</span>
          </div>
        </header>
        <ReactECharts option={dailyOption(s)} opts={svg} style={{ height: 240 }} notMerge />
      </section>
      <section className="vsc-card">
        <header><h3>Days lost or short, by cause</h3><p>Shortfall is against a typical full day of {s.pace.typical ?? '—'} columns: an estimate.</p></header>
        <table className="vsc-table">
          <thead><tr><th>Cause</th><th className="num">Days</th><th className="num">Done</th><th className="num">Short by about</th></tr></thead>
          <tbody>
            {s.causes.map(c => (
              <tr key={c.cause}>
                <td>{CAUSE_LABEL[c.cause]}<span className="vsc-sub">{c.dates.map(d => longDate(d, false)).join(', ')}</span></td>
                <td className="num">{c.days}</td><td className="num">{count(c.columns)}</td><td className="num">{count(c.shortfall)}</td>
              </tr>
            ))}
            {!s.causes.length && <tr><td colSpan={4} className="vsc-muted">No low days recorded.</td></tr>}
          </tbody>
        </table>
      </section>
      <section className="vsc-card">
        <header><h3>Put down to</h3><p>Set on each day in the daily log. "Not decided" waits on the contract.</p></header>
        <div className="vsc-parties">
          {s.parties.map(p => (
            <div key={p.party} className="vsc-party">
              <i style={{ background: PARTY_COLOURS[p.party] }} />
              <b>{PARTY_LABEL[p.party]}</b>
              <span>{plural(p.days, 'day')}, about {count(p.shortfall)} columns short</span>
            </div>
          ))}
        </div>
        {s.unreported.length > 0 && (
          <p className="vsc-note"><Warning size={14} /> {count(s.done.unreportedColumns)} columns were done on days with no report: {s.unreported.map(p => `${p.columns} ${p.kind === 'after' ? 'after the last report, ' : ''}${period(p.from, p.to)}`).join('; ')}.</p>
        )}
      </section>
    </div>
  )
}

// ── Map ────────────────────────────────────────────────────────────────────

function MapTab({ columns, loading, error, s, work }: { columns?: VscColumn[]; loading: boolean; error: string | null; s: VscSummary; work: NonNullable<VscRegister['work']> }) {
  const [filter, setFilter] = useState<MapFilter>('all')
  const [find, setFind] = useState('')
  const [picked, setPicked] = useState<VscColumn | null>(null)
  const byLabel = useMemo(() => new Map((columns ?? []).map(c => [c.label.toUpperCase(), c])), [columns])
  const found = find.trim() ? byLabel.get(find.trim().toUpperCase().replace(/^0+(?=\d)/, '')) ?? null : null
  const shown = picked ?? found
  if (loading) return <div className="vsc-card"><p className="vsc-muted">Loading {count(work.scopeColumns)} columns…</p></div>
  if (error || !columns) return <div className="vsc-card"><p className="vsc-state-bad">{error ?? 'The columns could not be loaded.'}</p></div>
  return (
    <div className="vsc-map-layout">
      <section className="vsc-card vsc-map-card">
        <header className="vsc-map-head">
          <div className="vsc-seg" role="group" aria-label="Show">
            {(['all', 'undated', 'flagged', 'measured'] as MapFilter[]).map(f => (
              <button key={f} type="button" className={filter === f ? 'on' : ''} onClick={() => setFilter(f)}>
                {f === 'all' ? 'All' : f === 'undated' ? `No date (${s.columns.undated})` : f === 'flagged' ? `Flagged (${s.columns.flagged})` : `Measured (${s.columns.measured})`}
              </button>
            ))}
          </div>
          <label className="vsc-find"><MagnifyingGlass size={14} /><input value={find} onChange={e => { setFind(e.target.value); setPicked(null) }} placeholder="Column no." inputMode="numeric" aria-label="Find a column" /></label>
        </header>
        <ColumnMap columns={columns} from={s.dates.startedOn} to={s.dates.completedOn ?? s.dates.lastReport} filter={filter} highlight={found?.label} selected={picked?.label} onSelect={setPicked} />
        <MapLegend from={s.dates.startedOn} to={s.dates.completedOn ?? s.dates.lastReport} undated={s.columns.undated} measured={s.columns.measured} />
      </section>
      <aside className="vsc-card vsc-col-card">
        {shown ? <ColumnDetail c={shown} /> : find.trim() ? <p className="vsc-muted">No column {find.trim()} in this work.</p> : (
          <p className="vsc-muted">Tap a column, or type its number, to see its date, where the date came from and what was measured.</p>
        )}
        <div className="vsc-trials">
          <h4>Trial columns</h4>
          <table className="vsc-table">
            <thead><tr><th>Col</th><th className="num">EGL</th><th className="num">Length</th><th className="num">Stone</th></tr></thead>
            <tbody>{columns.filter(c => c.isTrial).map(c => (
              <tr key={c.id}><td>{c.label}</td><td className="num">{c.depthEglM ?? '—'}</td><td className="num">{c.lengthM ?? '—'}</td><td className="num">{c.stoneM3 ?? '—'}</td></tr>
            ))}</tbody>
          </table>
        </div>
      </aside>
    </div>
  )
}

const SOURCE_LABEL: Record<string, string> = { daily_report: 'First named in the WhatsApp daily report', signed_sheet: 'Signed daily sheet', trial_sheet: 'Trial sheet (DPR 1.1)' }

function ColumnDetail({ c }: { c: VscColumn }) {
  return (
    <div className="vsc-col">
      <h4>Column {c.label}</h4>
      <dl>
        <dt>Date</dt><dd>{c.installedOn ? longDate(c.installedOn) : 'Not named in any report'}{c.shift ? `, ${c.shift} shift` : ''}</dd>
        <dt>Source</dt><dd>{c.dateSource ? SOURCE_LABEL[c.dateSource] ?? c.dateSource : '—'}</dd>
        <dt>Depth from EGL</dt><dd>{c.depthEglM != null ? `${c.depthEglM} m` : '—'}</dd>
        <dt>Length below COL</dt><dd>{c.lengthM != null ? `${c.lengthM} m` : 'Not measured (nominal 6.1 m)'}</dd>
        <dt>Stone</dt><dd>{c.stoneM3 != null ? `${c.stoneM3} m³` : '—'}{c.stoneBuckets != null ? ` (${c.stoneBuckets} buckets)` : ''}</dd>
        <dt>Sheet</dt><dd>{c.sheetRef ?? '—'}{c.measuredByName ? `, entered by ${c.measuredByName}` : ''}</dd>
        {c.easting != null && <><dt>E / N</dt><dd>{c.easting.toFixed(3)} / {c.northing?.toFixed(3)}</dd></>}
      </dl>
      {c.dateNote && <p className="vsc-flag"><Warning size={13} /> {c.dateNote}</p>}
    </div>
  )
}

// ── Daily log ──────────────────────────────────────────────────────────────

function DailyTab({ logs, s, canManage, onEdit, nominal }: { logs: VscDailyLog[]; s: VscSummary; canManage: boolean; onEdit: (l: VscDailyLog) => void; nominal: number }) {
  const [open, setOpen] = useState<string | null>(null)
  const byDate = useMemo(() => new Map(logs.map(l => [l.workDate, l])), [logs])
  return (
    <section className="vsc-card">
      <header><h3>Every day, {period(s.days[0]?.date ?? '', s.days[s.days.length - 1]?.date ?? '')}</h3><p>Metres are columns × {nominal} m. Open a row for Keller's own words and anything that had to be read into them.</p></header>
      <div className="vsc-table-wrap">
        <table className="vsc-table vsc-daily">
          <thead><tr><th /><th>Date</th><th className="num">Day</th><th className="num">Night</th><th className="num">Total</th><th className="num">Metres</th><th className="num">Running</th><th>Why low / note</th><th /></tr></thead>
          <tbody>
            {s.days.map(d => {
              const log = byDate.get(d.date)
              const isOpen = open === d.date
              if (!log) {
                return (
                  <tr key={d.date} className={d.unreported ? 'vsc-row-gap' : 'vsc-row-quiet'}>
                    <td /><td>{longDate(d.date)}</td>
                    <td colSpan={5} className="vsc-muted">{d.unreported ? 'No report: columns done, not reported day by day' : 'No report, no columns'}</td>
                    <td /><td />
                  </tr>
                )
              }
              const total = log.dayCols + log.nightCols
              return [
                <tr key={d.date} className={log.cause ? 'vsc-row-low' : undefined}>
                  <td>
                    <button type="button" className="vsc-icon" aria-expanded={isOpen} aria-label={isOpen ? 'Hide the source' : 'Show the source'} onClick={() => setOpen(isOpen ? null : d.date)}>
                      {isOpen ? <CaretDown size={13} /> : <CaretRight size={13} />}
                    </button>
                  </td>
                  <td>{longDate(d.date)}{log.entryKind === 'notice' && <span className="vsc-chip">Notice</span>}</td>
                  <td className="num">{log.dayCols}</td><td className="num">{log.nightCols}</td><td className="num"><b>{total}</b></td>
                  <td className="num">{(total * nominal).toFixed(1)}</td>
                  <td className="num">{d.cumulative != null ? count(d.cumulative) : '—'}</td>
                  <td>
                    {log.cause && <span className="vsc-cause"><i style={{ background: PARTY_COLOURS[log.party ?? 'unassigned'] }} />{CAUSE_LABEL[log.cause]} · {PARTY_LABEL[log.party ?? 'unassigned']}</span>}
                    {log.corrections.length > 0 && <span className="vsc-chip vsc-chip-warn" title={log.corrections.join('\n')}>{plural(log.corrections.length, 'correction')}</span>}
                  </td>
                  <td>{canManage && <button type="button" className="vsc-icon" aria-label={`Edit ${longDate(d.date)}`} onClick={() => onEdit(log)}><PencilSimple size={14} /></button>}</td>
                </tr>,
                isOpen && (
                  <tr key={`${d.date}-src`} className="vsc-src-row">
                    <td />
                    <td colSpan={8}>
                      <div className="vsc-src">
                        {log.remarks && <p><b>Remarks:</b> {log.remarks}</p>}
                        {log.corrections.length > 0 && <ul className="vsc-corrections">{log.corrections.map((c, i) => <li key={i}>{c}</li>)}</ul>}
                        <p className="vsc-muted">{log.columnsDated} columns take their date from this report. Posted by {log.sourceSender ?? '—'}, {siteTime(log.sourcePostedAt)}.{log.updatedByName ? ` Last edited by ${log.updatedByName}.` : ''}</p>
                        {log.sourceText && <pre>{log.sourceText}</pre>}
                      </div>
                    </td>
                  </tr>
                ),
              ]
            })}
          </tbody>
        </table>
      </div>
    </section>
  )
}

function DayForm({ log, projectId, onClose, onSaved }: { log: VscDailyLog; projectId: string; onClose: () => void; onSaved: () => void }) {
  const [cause, setCause] = useState<VscCause | ''>(log.cause ?? '')
  const [party, setParty] = useState<VscParty | ''>(log.party ?? '')
  const [remarks, setRemarks] = useState(log.remarks ?? '')
  const save = useMutation({
    mutationFn: () => vscApi.updateDaily(log.id, { projectId, cause: cause || null, party: cause ? party || null : null, remarks: remarks.trim() || null }),
    onSuccess: () => { toast.success(`${longDate(log.workDate)} saved`); onSaved() },
    onError: e => toast.error(message(e, 'Could not save the day.')),
  })
  return (
    <Modal open onClose={onClose} title={`${longDate(log.workDate)}: ${log.dayCols + log.nightCols} columns`} width={520}
      footer={<div className="vsc-form-foot"><button type="button" onClick={onClose}>Cancel</button><button type="button" className="vsc-primary" disabled={save.isPending} onClick={() => save.mutate()}>{save.isPending ? 'Saving…' : 'Save'}</button></div>}>
      <div className="vsc-form">
        <label>Why was it low?
          <select value={cause} onChange={e => setCause(e.target.value as VscCause | '')}>
            <option value="">Not a low day</option>
            {CAUSES.map(c => <option key={c} value={c}>{CAUSE_LABEL[c]}</option>)}
          </select>
        </label>
        <label>Put down to
          <select value={party} onChange={e => setParty(e.target.value as VscParty | '')} disabled={!cause}>
            <option value="">Not decided</option>
            {PARTIES.map(p => <option key={p} value={p}>{PARTY_LABEL[p]}</option>)}
          </select>
        </label>
        <label>Remarks<textarea rows={3} value={remarks} onChange={e => setRemarks(e.target.value)} maxLength={2000} /></label>
        <p className="vsc-muted">Who a lost day is put down to decides who can claim for it. Set it only where the record or the contract supports it.</p>
      </div>
    </Modal>
  )
}

// ── Load tests ─────────────────────────────────────────────────────────────

function Signature({ who, v }: { who: string; v: boolean | null | undefined }) {
  return <span className={`vsc-sig ${v === true ? 'yes' : v === false ? 'no' : 'unknown'}`}>{who}: {v === true ? 'signed' : v === false ? 'blank' : 'not seen'}</span>
}

function TestsTab({ tests, canManage, onEdit }: { tests: VscLoadTest[]; canManage: boolean; onEdit: (t: VscLoadTest) => void }) {
  return (
    <div className="vsc-tests">
      {tests.map(t => (
        <section key={t.id} className="vsc-card vsc-test">
          <header>
            <div>
              <h3>{t.code} <span className="vsc-muted">{t.kind === 'group' ? 'group plate load test' : 'single column load test'}</span></h3>
              <span className={`vsc-status vsc-status-${t.status}`}>{TEST_STATUS_LABEL[t.status]}</span>
            </div>
            {canManage && <button type="button" onClick={() => onEdit(t)}><PencilSimple size={14} />Enter readings</button>}
          </header>
          <dl className="vsc-test-facts">
            {t.pointConfirmedOn && <><dt>Point confirmed</dt><dd>{longDate(t.pointConfirmedOn)}</dd></>}
            <dt>Started</dt><dd>{t.startedAt ? siteTime(t.startedAt) : '—'}</dd>
            <dt>Completed</dt><dd>{longDate(t.completedOn)}</dd>
            <dt>Design load</dt><dd>{t.designLoadT != null ? `${t.designLoadT} t` : '—'}</dd>
            <dt>Settlement</dt><dd>{t.maxSettlementMm != null ? `${t.maxSettlementMm} mm max` : '—'}{t.netSettlementMm != null ? `, ${t.netSettlementMm} mm net` : ''}{t.reboundMm != null ? `, ${t.reboundMm} mm rebound` : ''}</dd>
          </dl>
          {t.signatures && <div className="vsc-sigs"><Signature who="Keller" v={t.signatures.keller} /><Signature who="KIPL" v={t.signatures.kipl} /><Signature who="UEED" v={t.signatures.ueed} /></div>}
          {t.stages.length > 1 && <ReactECharts option={loadCurveOption(t)} opts={svg} style={{ height: 200 }} notMerge />}
          {t.stages.length > 0 && (
            <table className="vsc-table">
              <thead><tr><th>Stage</th><th className="num">Planned t</th><th className="num">Actual t</th><th className="num">Held</th><th className="num">Settlement</th></tr></thead>
              <tbody>{t.stages.map((st, i) => (
                <tr key={i}><td>{st.label}</td><td className="num">{st.theoreticalT ?? '—'}</td><td className="num">{st.actualT ?? '—'}</td><td className="num">{st.holdMin != null ? `${st.holdMin} min` : '—'}</td><td className="num">{st.settlementMm != null ? `${st.settlementMm} mm` : '—'}</td></tr>
              ))}</tbody>
            </table>
          )}
          {t.resultNote && <p className="vsc-note">{t.resultNote}</p>}
        </section>
      ))}
    </div>
  )
}

/** A stage as typed: text until saved, so "1." can become "1.5". */
type StageText = Record<keyof VscStage, string>
const STAGE_NUMBERS: (keyof VscStage)[] = ['pct', 'theoreticalT', 'actualT', 'holdMin', 'settlementMm']
const blankStage = (): StageText => ({ label: '', pct: '', theoreticalT: '', actualT: '', holdMin: '', settlementMm: '' })
const stageText = (s: VscStage): StageText => ({
  label: s.label, pct: s.pct?.toString() ?? '', theoreticalT: s.theoreticalT?.toString() ?? '', actualT: s.actualT?.toString() ?? '',
  holdMin: s.holdMin?.toString() ?? '', settlementMm: s.settlementMm?.toString() ?? '',
})
const notNumber = (v: string) => v.trim() !== '' && !Number.isFinite(Number(v))

function TestForm({ test, projectId, onClose, onSaved }: { test: VscLoadTest; projectId: string; onClose: () => void; onSaved: () => void }) {
  const [completedOn, setCompletedOn] = useState(test.completedOn ?? '')
  const [design, setDesign] = useState(test.designLoadT?.toString() ?? '')
  const [max, setMax] = useState(test.maxSettlementMm?.toString() ?? '')
  const [net, setNet] = useState(test.netSettlementMm?.toString() ?? '')
  const [rebound, setRebound] = useState(test.reboundMm?.toString() ?? '')
  const [note, setNote] = useState(test.resultNote ?? '')
  const [stages, setStages] = useState<StageText[]>(test.stages.length ? test.stages.map(stageText) : [blankStage()])
  const [sig, setSig] = useState(test.signatures ?? { keller: null, kipl: null, ueed: null })
  const setStage = (i: number, k: keyof VscStage, v: string) => setStages(xs => xs.map((s, j) => (j === i ? { ...s, [k]: v } : s)))
  const bad = [design, max, net, rebound].some(notNumber) || stages.some(st => STAGE_NUMBERS.some(k => notNumber(st[k])))
  const save = useMutation({
    mutationFn: () => vscApi.updateTest(test.id, {
      projectId, completedOn: completedOn || null, designLoadT: numOrNull(design), maxSettlementMm: numOrNull(max), netSettlementMm: numOrNull(net), reboundMm: numOrNull(rebound),
      resultNote: note.trim() || null, signatures: sig,
      stages: stages.filter(s => s.label.trim()).map(s => ({
        label: s.label.trim(), pct: numOrNull(s.pct), theoreticalT: numOrNull(s.theoreticalT), actualT: numOrNull(s.actualT),
        holdMin: numOrNull(s.holdMin), settlementMm: numOrNull(s.settlementMm),
      })),
    }),
    onSuccess: () => { toast.success(`${test.code} saved`); onSaved() },
    onError: e => toast.error(message(e, 'Could not save the test.')),
  })
  const tri = (v: boolean | null) => (v === true ? 'yes' : v === false ? 'no' : '')
  const fromTri = (v: string) => (v === 'yes' ? true : v === 'no' ? false : null)
  return (
    <Modal open onClose={onClose} title={`${test.code}: readings`} width={720}
      footer={<div className="vsc-form-foot"><button type="button" onClick={onClose}>Cancel</button><button type="button" className="vsc-primary" disabled={bad || save.isPending} onClick={() => save.mutate()}>{save.isPending ? 'Saving…' : 'Save'}</button></div>}>
      <div className="vsc-form">
        <div className="vsc-form-row">
          <label>Completed on<input type="date" value={completedOn} onChange={e => setCompletedOn(e.target.value)} /></label>
          <label>Design load (t)<input inputMode="decimal" value={design} onChange={e => setDesign(e.target.value)} /></label>
        </div>
        <div className="vsc-form-row">
          <label>Max settlement (mm)<input inputMode="decimal" value={max} onChange={e => setMax(e.target.value)} /></label>
          <label>Net settlement (mm)<input inputMode="decimal" value={net} onChange={e => setNet(e.target.value)} /></label>
          <label>Rebound (mm)<input inputMode="decimal" value={rebound} onChange={e => setRebound(e.target.value)} /></label>
        </div>
        <fieldset className="vsc-stages">
          <legend>Stages</legend>
          <div className="vsc-stage vsc-stage-head"><span>Stage</span><span>Planned t</span><span>Actual t</span><span>Held min</span><span>Settl. mm</span><span /></div>
          {stages.map((st, i) => (
            <div key={i} className="vsc-stage">
              <input aria-label="Stage" value={st.label} onChange={e => setStage(i, 'label', e.target.value)} placeholder="e.g. 100%" />
              <input aria-label="Planned load" inputMode="decimal" value={st.theoreticalT} onChange={e => setStage(i, 'theoreticalT', e.target.value)} />
              <input aria-label="Actual load" inputMode="decimal" value={st.actualT} onChange={e => setStage(i, 'actualT', e.target.value)} />
              <input aria-label="Held minutes" inputMode="numeric" value={st.holdMin} onChange={e => setStage(i, 'holdMin', e.target.value)} />
              <input aria-label="Settlement" inputMode="decimal" value={st.settlementMm} onChange={e => setStage(i, 'settlementMm', e.target.value)} />
              <button type="button" className="vsc-icon" aria-label="Remove stage" onClick={() => setStages(xs => xs.filter((_, j) => j !== i))}>×</button>
            </div>
          ))}
          <button type="button" onClick={() => setStages(xs => [...xs, blankStage()])}>Add stage</button>
        </fieldset>
        <div className="vsc-form-row">
          {(['keller', 'kipl', 'ueed'] as const).map(k => (
            <label key={k}>{k === 'kipl' ? 'KIPL' : k === 'ueed' ? 'UEED' : 'Keller'} signature
              <select value={tri(sig[k])} onChange={e => setSig(x => ({ ...x, [k]: fromTri(e.target.value) }))}>
                <option value="">Not seen</option><option value="yes">Signed</option><option value="no">Blank</option>
              </select>
            </label>
          ))}
        </div>
        <label>Notes<textarea rows={3} value={note} onChange={e => setNote(e.target.value)} maxLength={2000} /></label>
      </div>
    </Modal>
  )
}

// ── Instructions & incidents ───────────────────────────────────────────────

function EventsTab({ events, canManage, onEdit }: { events: VscEvent[]; canManage: boolean; onEdit: (e: VscEvent) => void }) {
  const [open, setOpen] = useState<string | null>(null)
  return (
    <section className="vsc-card">
      <header><h3>Instructions, notices and incidents</h3><p>From the coordination group, in order. Open ones still need something done.</p></header>
      <ol className="vsc-timeline">
        {events.map(e => (
          <li key={e.id} className={`vsc-ev vsc-ev-${e.status}`}>
            <div className="vsc-ev-when">{siteTime(e.occurredAt)}</div>
            <div className="vsc-ev-body">
              <div className="vsc-ev-head">
                <span className="vsc-chip">{EVENT_KIND_LABEL[e.kind] ?? e.kind}</span>
                <b>{e.title}</b>
                <span className={`vsc-status vsc-status-ev-${e.status}`}>{EVENT_STATUS_LABEL[e.status]}</span>
                {e.party && <span className="vsc-cause"><i style={{ background: PARTY_COLOURS[e.party] }} />{PARTY_LABEL[e.party]}</span>}
              </div>
              {e.detail && <p>{e.detail}</p>}
              {e.followUp && <p className="vsc-follow"><b>Follow-up:</b> {e.followUp}</p>}
              <div className="vsc-ev-foot">
                <span className="vsc-muted">{e.author ?? (e.raisedBy ? ORG_LABEL[e.raisedBy] : '')}</span>
                {e.sourceText && <button type="button" className="vsc-link" onClick={() => setOpen(open === e.id ? null : e.id)}>{open === e.id ? 'Hide the message' : 'Show the message'}</button>}
                {canManage && <button type="button" className="vsc-link" onClick={() => onEdit(e)}>Update</button>}
              </div>
              {open === e.id && e.sourceText && <pre className="vsc-src-pre">{e.sourceText}</pre>}
            </div>
          </li>
        ))}
      </ol>
    </section>
  )
}

function EventForm({ ev, projectId, onClose, onSaved }: { ev: VscEvent; projectId: string; onClose: () => void; onSaved: () => void }) {
  const [status, setStatus] = useState<VscEventStatus>(ev.status)
  const [party, setParty] = useState<VscParty | ''>(ev.party ?? '')
  const [follow, setFollow] = useState(ev.followUp ?? '')
  const save = useMutation({
    mutationFn: () => vscApi.updateEvent(ev.id, { projectId, status, party: party || null, followUp: follow.trim() || null }),
    onSuccess: () => { toast.success('Saved'); onSaved() },
    onError: e => toast.error(message(e, 'Could not save.')),
  })
  return (
    <Modal open onClose={onClose} title={ev.title} width={520}
      footer={<div className="vsc-form-foot"><button type="button" onClick={onClose}>Cancel</button><button type="button" className="vsc-primary" disabled={save.isPending} onClick={() => save.mutate()}>{save.isPending ? 'Saving…' : 'Save'}</button></div>}>
      <div className="vsc-form">
        <label>Status
          <select value={status} onChange={e => setStatus(e.target.value as VscEventStatus)}>
            {(Object.keys(EVENT_STATUS_LABEL) as VscEventStatus[]).map(k => <option key={k} value={k}>{EVENT_STATUS_LABEL[k]}</option>)}
          </select>
        </label>
        <label>Put down to
          <select value={party} onChange={e => setParty(e.target.value as VscParty | '')}>
            <option value="">—</option>
            {PARTIES.map(p => <option key={p} value={p}>{PARTY_LABEL[p]}</option>)}
          </select>
        </label>
        <label>Follow-up<textarea rows={3} value={follow} onChange={e => setFollow(e.target.value)} maxLength={2000} placeholder="What was done about it, and where it is recorded" /></label>
      </div>
    </Modal>
  )
}

// ── Gaps in the record ─────────────────────────────────────────────────────

function GapsTab({ s, columns, logs }: { s: VscSummary; columns?: VscColumn[]; logs: VscDailyLog[] }) {
  const flagged = (columns ?? []).filter(c => !c.isTrial && c.dateNote)
  const corrected = logs.filter(l => l.corrections.length)
  return (
    <div className="vsc-grid">
      <section className="vsc-card vsc-span">
        <header><h3>What the record doesn't settle</h3><p>Each of these needs Keller's signed daily sheets, or the test sheets, to close.</p></header>
        <ul className="vsc-checks">{s.checks.map((c, i) => <li key={i}><Warning size={14} weight="fill" />{c}</li>)}</ul>
        {s.anomalies.length > 0 && <ul className="vsc-checks vsc-checks-bad">{s.anomalies.map((a, i) => <li key={i}>{a}</li>)}</ul>}
      </section>
      <section className="vsc-card">
        <header><h3>Columns with no date ({count(s.columns.undated)})</h3><p>Never named in a daily report.</p></header>
        <p className="vsc-ranges">{s.columns.undatedRanges.join(', ') || 'None'}</p>
        {s.dates.silentDays.length > 0 && <p className="vsc-muted">Days with no report and no columns by the running total: {s.dates.silentDays.map(d => longDate(d, false)).join(', ')}.</p>}
      </section>
      <section className="vsc-card">
        <header><h3>Columns named twice, or impossibly ({count(s.columns.flagged)})</h3></header>
        {columns ? (
          <ul className="vsc-flags">{flagged.map(c => <li key={c.id}><b>{c.label}</b> {c.dateNote}</li>)}</ul>
        ) : <p className="vsc-muted">Loading…</p>}
      </section>
      <section className="vsc-card vsc-span">
        <header><h3>Reports read with corrections ({corrected.length})</h3></header>
        <table className="vsc-table">
          <thead><tr><th>Report</th><th>What was read</th></tr></thead>
          <tbody>{corrected.map(l => (
            <tr key={l.id}><td>{longDate(l.workDate)}</td><td>{l.corrections.map((c, i) => <span key={i} className="vsc-correction">{c}</span>)}</td></tr>
          ))}</tbody>
        </table>
      </section>
    </div>
  )
}

// ── Signed sheets ──────────────────────────────────────────────────────────

function SheetImport({ projectId, onClose, onSaved }: { projectId: string; onClose: () => void; onSaved: () => void }) {
  const [text, setText] = useState('')
  const [checked, setChecked] = useState<MeasurementResult | null>(null)
  const parsed = useMemo(() => parseSheet(text), [text])
  const check = useMutation({
    mutationFn: () => vscApi.measurements(projectId, parsed.rows, true).then(r => r.data),
    onSuccess: r => setChecked(r),
    onError: e => toast.error(message(e, 'Could not check the rows.')),
  })
  const save = useMutation({
    mutationFn: () => vscApi.measurements(projectId, parsed.rows, false).then(r => r.data),
    onSuccess: r => { toast.success(`${plural(r.updated ?? 0, 'column')} updated from the signed sheets`); onSaved() },
    onError: e => toast.error(message(e, 'Nothing was saved.')),
  })
  const readFile = (f: File | undefined) => {
    if (!f) return
    if (f.size > 2_000_000) { toast.error('That file is too large; paste the rows instead.'); return }
    f.text().then(t => { setText(t); setChecked(null) })
  }
  const ok = checked && checked.errors.length === 0 && parsed.problems.length === 0
  return (
    <Modal open onClose={onClose} title="Enter columns from the signed daily sheets" width={760}
      footer={
        <div className="vsc-form-foot">
          <button type="button" onClick={onClose}>Cancel</button>
          <button type="button" disabled={!parsed.rows.length || parsed.problems.length > 0 || check.isPending} onClick={() => check.mutate()}>{check.isPending ? 'Checking…' : 'Check'}</button>
          <button type="button" className="vsc-primary" disabled={!ok || save.isPending} onClick={() => save.mutate()}>
            {save.isPending ? 'Saving…' : ok ? `Save ${plural(checked!.ready ?? 0, 'column')}` : 'Save'}
          </button>
        </div>
      }>
      <div className="vsc-form">
        <p className="vsc-muted">
          Copy the rows from the sheet in Excel and paste them here, headings and all, or choose a CSV file. Blank cells keep what is already recorded.
          Without headings the columns are read as: <code>{SHEET_TEMPLATE}</code>
        </p>
        <label className="vsc-file"><UploadSimple size={14} />Choose a CSV file<input type="file" accept=".csv,.tsv,.txt,text/csv,text/plain" onChange={e => readFile(e.target.files?.[0])} /></label>
        <textarea className="vsc-paste" rows={8} value={text} onChange={e => { setText(e.target.value); setChecked(null) }} placeholder={'Stone Column No.\tColumn depth from EGL (m)\tColumn depth from COL (m)\tNos of Bucket Stone\tQuantity Cum\n897\t8.70\t6.12\t4\t5.57'} aria-label="Rows from the signed sheets" />
        {text.trim() && (
          <p className="vsc-muted">{plural(parsed.rows.length, 'row')} read{parsed.headed ? ' by their headings' : ' in the template order'}.</p>
        )}
        {parsed.problems.length > 0 && <ul className="vsc-checks vsc-checks-bad">{parsed.problems.map((p, i) => <li key={i}>{p}</li>)}</ul>}
        {checked && checked.errors.length > 0 && (
          <ul className="vsc-checks vsc-checks-bad">{checked.errors.map((e, i) => <li key={i}>Line {parsed.lines[e.row - 1] ?? e.row} (column {e.label}): {e.message}</li>)}</ul>
        )}
        {ok && <p className="vsc-good"><Circle size={10} weight="fill" /> All {plural(checked!.ready ?? 0, 'row')} check out. Nothing is saved until you press Save.</p>}
        {parsed.rows.length > 0 && (
          <div className="vsc-table-wrap vsc-preview">
            <table className="vsc-table">
              <thead><tr><th>Column</th><th>Date</th><th>Shift</th><th className="num">EGL</th><th className="num">Length</th><th className="num">Buckets</th><th className="num">Stone</th><th>Sheet</th></tr></thead>
              <tbody>{parsed.rows.slice(0, 8).map((r, i) => (
                <tr key={i}><td>{r.label}</td><td>{r.installedOn ?? ''}</td><td>{r.shift ?? ''}</td><td className="num">{r.depthEglM ?? ''}</td><td className="num">{r.lengthM ?? ''}</td><td className="num">{r.stoneBuckets ?? ''}</td><td className="num">{r.stoneM3 ?? ''}</td><td>{r.sheetRef ?? ''}</td></tr>
              ))}</tbody>
            </table>
            {parsed.rows.length > 8 && <p className="vsc-muted">…and {parsed.rows.length - 8} more.</p>}
          </div>
        )}
        <p className="vsc-muted"><ArrowsClockwise size={12} /> A date from a signed sheet replaces the WhatsApp date; the old one stays in the column's note.</p>
      </div>
    </Modal>
  )
}
