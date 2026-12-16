import { useState, type ReactNode } from 'react'
import { useMutation, useQueryClient } from '@tanstack/react-query'
import { ArrowSquareOut, Cube, Flask, Gauge, PencilSimple, Scales, Seal, Trash, Warning } from '@phosphor-icons/react'
import { Modal } from '@/components/ui/Modal'
import { Button } from '@/components/ui/Button'
import { Input } from '@/components/ui/Input'
import { formatDate } from '@/lib/date'
import { toast } from '@/lib/notify'
import { qaApi } from '@/api/qa.api'
import { PROJECT_GRADES, type CubeRow, type GradeAcceptance, type LabMachine } from './cubeContract'
import { calibrationMeter, densityRange, signatureShare, siteCtm, strengthMeter, uncalibratedBreaks } from './qaMeters'
import { CalibrationGauge, StrengthGauge } from './QaMeterCharts'
import '../fleet/DieselRegister.css'
import './QaCubeHero.css'

function serverMessage(e: unknown, fallback: string): string {
  const m = (e as { response?: { data?: { message?: unknown } } })?.response?.data?.message
  return typeof m === 'string' ? m : Array.isArray(m) ? m.join('. ') : fallback
}

function HeroStat({ tone, icon, label, value, sub }: { tone: string; icon: ReactNode; label: string; value: string; sub: string }) {
  return <div className={`dz-glass dz-stat dz-tone-${tone}`}>
    <span className="dz-stat-icon">{icon}</span>
    <span className="dz-stat-label">{label}</span>
    <strong className="dz-stat-value">{value}</strong>
    <small className="dz-stat-sub">{sub}</small>
  </div>
}

const CAL_LEVEL: Record<'ok' | 'due' | 'expired' | 'none', { cls: string; text: string }> = {
  ok: { cls: 'good', text: 'In calibration' },
  due: { cls: 'watch', text: 'Due for calibration' },
  expired: { cls: 'low', text: 'Out of calibration' },
  none: { cls: 'unknown', text: 'Not recorded' },
}

/**
 * The cube register's dashboard, in the diesel register's dark glass: the
 * CTM's calibration dial, a strength dial for each grade the project pours,
 * and the register's state in four figures.
 */
export function QaCubeHero({ rows, grades, machines, canManage, projectId, onReport }: {
  rows: CubeRow[]
  grades: GradeAcceptance[]
  machines: LabMachine[]
  canManage: boolean
  projectId: string
  onReport: () => void
}) {
  const [ctmOpen, setCtmOpen] = useState(false)
  const ctm = siteCtm(machines)
  const cal = calibrationMeter(ctm)
  const level = CAL_LEVEL[cal.level]
  const signed = signatureShare(rows)
  const unverified = uncalibratedBreaks(rows)
  const density = densityRange(rows)
  const due = rows.filter(r => r.stage === '7D_DUE' || r.stage === '28D_DUE').length
  const atRisk = rows.filter(r => r.atRisk).length

  return <div className="dz qa-hero-wrap">
    <div className="dz-hero">
      <span className="dz-orb dz-orb-a" aria-hidden="true" /><span className="dz-orb dz-orb-b" aria-hidden="true" /><span className="dz-orb dz-orb-c" aria-hidden="true" />
      <div className="dz-glass dz-gauge-card">
        <div className="dz-gauge-head">
          <span className="dz-eyebrow"><Gauge size={14} weight="fill" />CTM calibration</span>
          <span className={`dz-level dz-level-${level.cls}`}><span className="dz-level-dot" />{level.text}</span>
        </div>
        <CalibrationGauge daysLeft={cal.daysLeft} level={cal.level} text={cal.text} />
        <p className="dz-cover-text">
          {ctm ? [ctm.name, [ctm.make, ctm.model].filter(Boolean).join(' '), ctm.capacityKn ? `${Number(ctm.capacityKn)} kN` : null].filter(Boolean).join(' · ') : 'The compression testing machine is not in the lab register yet.'}
          {unverified > 0 && <><br /><strong className="qa-hero-warn">{unverified} break{unverified === 1 ? '' : 's'} on a machine not in calibration</strong></>}
        </p>
        <div className="qa-hero-actions">
          {canManage && <button type="button" onClick={() => setCtmOpen(true)}><Seal size={15} />{ctm ? 'CTM & calibration' : 'Add the CTM'}</button>}
          <button type="button" onClick={onReport}><Flask size={15} />Monthly report</button>
        </div>
      </div>
      <div className="dz-hero-side">
        <div className="dz-hero-title">
          <span className="dz-eyebrow">IS 456 · IS 516 · Tender Clause 33</span>
          <h2>Concrete cube register</h2>
          <p>Each dial is the latest IS 456 group of four 28-day results: red below fck − 3, amber below the group minimum, green beyond.</p>
        </div>
        <div className="qa-hero-gauges">
          {PROJECT_GRADES.map(g => {
            const m = strengthMeter(g, grades.find(x => x.grade === g))
            return <div key={g} className="dz-glass qa-hero-gauge">
              <div className="dz-gauge-head">
                <span className="dz-eyebrow"><Cube size={14} weight="fill" />{g} · fck {m.fck}</span>
                <span className="qa-hero-limits">≥ {m.groupMin} group · ≥ {m.individualMin} each</span>
              </div>
              <StrengthGauge m={m} />
            </div>
          })}
        </div>
        <div className="dz-stats qa-hero-stats">
          <HeroStat tone="blue" icon={<Cube size={18} weight="duotone" />} label="Sets in the register" value={String(rows.length)}
            sub={`${rows.filter(r => r.registerNo != null).length} numbered as in the book`} />
          <HeroStat tone={due ? 'amber' : 'green'} icon={<Warning size={18} weight="duotone" />} label="Breaks due" value={String(due)}
            sub={atRisk ? `${atRisk} at risk at 7 days` : 'None at risk'} />
          <HeroStat tone={signed.ueedPct === 100 ? 'green' : 'violet'} icon={<Seal size={18} weight="duotone" />} label="UEED countersigned"
            value={signed.ueedPct == null ? '—' : `${signed.ueedPct}%`} sub={`${signed.ueed} of ${signed.lines} crushed lines`} />
          <HeroStat tone="cyan" icon={<Scales size={18} weight="duotone" />} label="Density" value={density ? `${density.min.toFixed(3)}–${density.max.toFixed(3)}` : '—'}
            sub={density ? `g/cm³ over ${density.cubes} weighed cubes` : 'No cubes weighed yet'} />
        </div>
      </div>
    </div>
    <CtmModal open={ctmOpen} onClose={() => setCtmOpen(false)} ctm={ctm} projectId={projectId} />
  </div>
}

/** The site CTM's details and its calibrations, with certificates. */
function CtmModal({ open, onClose, ctm, projectId }: { open: boolean; onClose: () => void; ctm: LabMachine | null; projectId: string }) {
  const qc = useQueryClient()
  const refresh = () => { void qc.invalidateQueries({ queryKey: ['qa-equipment'] }); void qc.invalidateQueries({ queryKey: ['qa-cubes'] }) }
  const [machine, setMachine] = useState({ name: '', make: '', model: '', serialNo: '', capacityKn: '', location: '' })
  const [editing, setEditing] = useState(false)
  const [cal, setCal] = useState({ calibratedOn: '', validUntil: '', agency: '', certificateNo: '', remarks: '' })
  const [file, setFile] = useState<File | null>(null)
  const [forId, setForId] = useState<string | null | undefined>(undefined)
  const key = open ? (ctm?.id ?? null) : undefined
  if (key !== forId) {
    setForId(key)
    setEditing(!ctm)
    setMachine({
      name: ctm?.name ?? 'Compression testing machine', make: ctm?.make ?? '', model: ctm?.model ?? '', serialNo: ctm?.serialNo ?? '',
      capacityKn: ctm?.capacityKn != null ? String(Number(ctm.capacityKn)) : '', location: ctm?.location ?? 'Site lab',
    })
    setCal({ calibratedOn: '', validUntil: '', agency: '', certificateNo: '', remarks: '' })
    setFile(null)
  }

  const saveMachine = useMutation({
    mutationFn: () => (ctm ? qaApi.updateEquipment(ctm.id, machine) : qaApi.createEquipment({ ...machine, projectId })),
    onSuccess: () => { refresh(); setEditing(false); toast.success('CTM saved') },
    onError: (e) => toast.error(serverMessage(e, 'The CTM could not be saved')),
  })
  const addCal = useMutation({
    mutationFn: async () => {
      if (!ctm) throw new Error('Save the CTM first')
      const certificateUrl = file ? (await qaApi.uploadCertificate(file)).data?.url : undefined
      return qaApi.addCalibration(ctm.id, { ...cal, validUntil: cal.validUntil || undefined, certificateUrl })
    },
    onSuccess: () => { refresh(); setCal({ calibratedOn: '', validUntil: '', agency: '', certificateNo: '', remarks: '' }); setFile(null); toast.success('Calibration recorded') },
    onError: (e) => toast.error(serverMessage(e, (e as Error)?.message || 'The calibration could not be recorded')),
  })
  const removeCal = useMutation({
    mutationFn: (id: string) => qaApi.removeCalibration(id),
    onSuccess: () => { refresh(); toast.success('Calibration removed') },
    onError: (e) => toast.error(serverMessage(e, 'The calibration could not be removed')),
  })
  const set = (k: keyof typeof machine) => (e: { target: { value: string } }) => setMachine(m => ({ ...m, [k]: e.target.value }))
  const setC = (k: keyof typeof cal) => (e: { target: { value: string } }) => setCal(c => ({ ...c, [k]: e.target.value }))

  return <Modal open={open} onClose={onClose} title="Compression testing machine" width={680}
    footer={<Button variant="ghost" onClick={onClose}>Close</Button>}>
    <div className="qa-ctm">
      <section>
        <div className="qa-ctm-head">
          <h3>The machine</h3>
          {ctm && !editing && <button type="button" className="qa-link" onClick={() => setEditing(true)}><PencilSimple size={13} />Edit</button>}
        </div>
        {editing ? <>
          <div className="qa-ctm-grid">
            <Input label="Name" value={machine.name} onChange={set('name')} />
            <Input label="Make" placeholder="e.g. AIMIL, HEICO" value={machine.make} onChange={set('make')} />
            <Input label="Model" value={machine.model} onChange={set('model')} />
            <Input label="Serial no." value={machine.serialNo} onChange={set('serialNo')} />
            <Input label="Capacity (kN)" type="number" placeholder="e.g. 2000" value={machine.capacityKn} onChange={set('capacityKn')} />
            <Input label="Where" value={machine.location} onChange={set('location')} />
          </div>
          <div className="qa-ctm-row"><Button variant="primary" size="sm" loading={saveMachine.isPending} onClick={() => saveMachine.mutate()}>{ctm ? 'Save' : 'Add the CTM'}</Button></div>
        </> : ctm && <p className="qa-ctm-facts">
          {[ctm.make, ctm.model].filter(Boolean).join(' ') || 'Make not entered'}{ctm.serialNo ? ` · serial ${ctm.serialNo}` : ''}{ctm.capacityKn ? ` · ${Number(ctm.capacityKn)} kN` : ''}{ctm.location ? ` · ${ctm.location}` : ''}
        </p>}
      </section>

      {ctm && <section>
        <h3>Record a calibration</h3>
        <div className="qa-ctm-grid">
          <Input label="Calibrated on *" type="date" value={cal.calibratedOn} onChange={setC('calibratedOn')} />
          <Input label="Valid until" type="date" value={cal.validUntil} onChange={setC('validUntil')} hint="Blank: a year less a day" />
          <Input label="Calibrated by (agency)" placeholder="e.g. NABL-accredited lab" value={cal.agency} onChange={setC('agency')} />
          <Input label="Certificate no." value={cal.certificateNo} onChange={setC('certificateNo')} />
        </div>
        <label className="qa-ctm-file">
          <span>Certificate (PDF or photo)</span>
          <input type="file" accept="application/pdf,image/jpeg,image/png,image/webp" onChange={e => setFile(e.target.files?.[0] ?? null)} />
        </label>
        <Input label="Remarks" value={cal.remarks} onChange={setC('remarks')} />
        <div className="qa-ctm-row">
          <Button variant="primary" size="sm" loading={addCal.isPending} disabled={!cal.calibratedOn} onClick={() => addCal.mutate()}>Record calibration</Button>
        </div>
      </section>}

      {ctm && <section>
        <h3>Calibration history</h3>
        {ctm.calibrations.length === 0 ? <p className="qa-ctm-empty">None recorded. Every cube crushed on this machine is unverified until one is.</p> : (
          <ul className="qa-ctm-list">
            {ctm.calibrations.map(c => <li key={c.id}>
              <div>
                <strong>{formatDate(c.calibratedOn)} – {formatDate(c.validUntil)}</strong>
                <span>{[c.agency, c.certificateNo ? `cert. ${c.certificateNo}` : null, c.remarks].filter(Boolean).join(' · ') || 'No details'}</span>
              </div>
              <div className="qa-ctm-li-actions">
                {c.certificateUrl && <a href={c.certificateUrl} target="_blank" rel="noreferrer"><ArrowSquareOut size={13} />Certificate</a>}
                <button type="button" title="Remove this calibration" onClick={() => { if (confirm(`Remove the calibration of ${c.calibratedOn}?`)) removeCal.mutate(c.id) }}><Trash size={13} /></button>
              </div>
            </li>)}
          </ul>
        )}
      </section>}
    </div>
  </Modal>
}
