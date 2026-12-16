import { useState, type CSSProperties, type ReactNode } from 'react'
import { PencilSimple, Trash } from '@phosphor-icons/react'
import { Modal } from '@/components/ui/Modal'
import { Button } from '@/components/ui/Button'
import { Input } from '@/components/ui/Input'
import { formatDate } from '@/lib/date'
import {
  registerLines, registerOrder, ageDays, num, densityGcc, parseWeight, calibrationProblem,
  registerEntryForm, registerEntryPayload, registerEntryProblems,
  type CubeRow, type RegisterCube, type RegisterEntryForm,
} from './cubeContract'

const C = {
  ink: '#0f172a', ink2: '#475569', ink3: '#94a3b8', rule: '#e2e8f0', ruleStrong: '#cbd5e1',
  blue: '#2563eb', green: '#047857', amber: '#b45309', red: '#b91c1c', paper: '#fff', band: '#f8fafc',
}

/** Normal concrete is about 2.35–2.55 g/cm³; well outside it, look at the cube. */
const DENSITY_LOW = 2.3
const DENSITY_HIGH = 2.6

export type Badge = { label: string; bg: string; color: string; border: string }
export type SignField = 'signedKipl7d' | 'signedUeed7d' | 'signedKipl28d' | 'signedUeed28d'

const td: CSSProperties = {
  padding: '5px 8px', borderRight: '1px solid ' + C.rule, borderBottom: '1px solid ' + C.rule,
  fontVariantNumeric: 'tabular-nums', verticalAlign: 'middle', whiteSpace: 'nowrap',
}
const num2 = (n: number | null | undefined, dp: number) => (n == null ? '' : n.toFixed(dp))

function Blank() {
  return <span style={{ color: C.ink3 }}>—</span>
}

function Density({ g }: { g: number | null }) {
  if (g == null) return <Blank />
  const odd = g < DENSITY_LOW || g > DENSITY_HIGH
  return (
    <span style={{ color: odd ? C.amber : C.ink, fontWeight: odd ? 700 : 400 }}
      title={odd ? 'Outside the usual 2.35–2.55 g/cm³: check the cube was full size and properly compacted' : undefined}>
      {g.toFixed(3)}
    </span>
  )
}

function SignCell({ signed, tested, who, busy, onToggle }: {
  signed: boolean; tested: boolean; who: 'KIPL' | 'UEED'; busy: boolean; onToggle: () => void
}) {
  if (!tested) return <Blank />
  const style: CSSProperties = signed
    ? { background: '#ecfdf5', color: C.green, border: '1px solid #a7f3d0' }
    : who === 'UEED'
      ? { background: '#fffbeb', color: C.amber, border: '1px solid #fde68a' }
      : { background: C.band, color: C.ink2, border: '1px solid ' + C.rule }
  return (
    <button type="button" disabled={busy} onClick={onToggle}
      title={signed ? `Signed by ${who}. Click to mark it unsigned.` : `Click once ${who} has signed this line in the book.`}
      style={{ ...style, padding: '2px 8px', borderRadius: 6, fontSize: 11, fontWeight: 700, cursor: busy ? 'wait' : 'pointer' }}>
      {signed ? '✓ Signed' : who === 'UEED' ? 'Not signed' : 'Sign'}
    </button>
  )
}

/**
 * The concrete cube register laid out as the site's book is: per S.No the
 * casting date, location and grade, then for each age the date of testing
 * and three lines (weight, density, failure load, strength), the age, the
 * average and the KIPL and UEED signatures.
 */
export function CubeRegisterBook({ rows, badgeFor, onRecord, onEdit, onDelete, onSign, signingId }: {
  rows: CubeRow[]
  badgeFor: (c: CubeRow) => Badge
  onRecord: (age: '7d' | '28d', c: CubeRow) => void
  onEdit: (c: CubeRow) => void
  onDelete: (c: CubeRow) => void
  onSign: (c: CubeRow, field: SignField, value: boolean) => void
  signingId: string | null
}) {
  const head = ['S.No', 'Date of casting', 'Location', 'Grade', 'Date of testing', 'Weight (g)', 'Density (g/cm³)', 'Age (days)',
    'Failure load (kN)', 'Comp. strength (N/mm²)', 'Avg. comp. strength (N/mm²)', 'KIPL', 'UEED', 'Remarks', '']

  return (
    <div style={{ overflowX: 'auto' }}>
      <table style={{ width: '100%', borderCollapse: 'separate', borderSpacing: 0, minWidth: 1280, fontSize: 12, color: C.ink }}>
        <thead>
          <tr style={{ background: C.band }}>
            {head.map((h, i) => (
              <th key={i} style={{ ...td, borderBottom: '1.5px solid ' + C.ruleStrong, fontSize: 10, fontWeight: 700, color: C.ink2, textTransform: 'uppercase', letterSpacing: '0.05em', textAlign: i >= 5 && i <= 10 ? 'right' : 'left', whiteSpace: 'normal', minWidth: i === 2 || i === 13 ? 150 : undefined }}>
                {h}
              </th>
            ))}
          </tr>
        </thead>
        <tbody>
          {registerOrder(rows).map(c => <SetRows key={c.id} c={c} badge={badgeFor(c)} onRecord={onRecord} onEdit={onEdit} onDelete={onDelete} onSign={onSign} busy={signingId === c.id} />)}
        </tbody>
      </table>
    </div>
  )
}

function SetRows({ c, badge, onRecord, onEdit, onDelete, onSign, busy }: {
  c: CubeRow; badge: Badge
  onRecord: (age: '7d' | '28d', c: CubeRow) => void
  onEdit: (c: CubeRow) => void
  onDelete: (c: CubeRow) => void
  onSign: (c: CubeRow, field: SignField, value: boolean) => void
  busy: boolean
}) {
  const fck = num(c.fckRequiredMpa)
  const ages: { age: '7d' | '28d'; due?: string | null; broke?: string | null; lines: RegisterCube[]; avg: number | null; kipl: SignField; ueed: SignField }[] = [
    { age: '7d', due: c.test7dDate, broke: c.break7dDate, lines: registerLines(c, '7d'), avg: num(c.avgStrength7dMpa), kipl: 'signedKipl7d', ueed: 'signedUeed7d' },
    { age: '28d', due: c.test28dDate, broke: c.break28dDate, lines: registerLines(c, '28d'), avg: num(c.avgStrength28dMpa), kipl: 'signedKipl28d', ueed: 'signedUeed28d' },
  ]
  const setEdge = { borderBottom: '2px solid ' + C.ruleStrong }
  const out: ReactNode[] = []

  ages.forEach((a, ai) => {
    const tested = !!a.broke && a.lines.some(l => l.loadKn != null)
    a.lines.forEach((l, li) => {
      const first = ai === 0 && li === 0
      const lastOfSet = ai === 1 && li === 2
      const cell = (extra?: CSSProperties): CSSProperties => ({ ...td, ...(lastOfSet ? setEdge : {}), ...extra })
      const block = (extra?: CSSProperties): CSSProperties => ({ ...td, ...(ai === 1 ? setEdge : {}), ...extra })
      out.push(
        <tr key={`${c.id}-${a.age}-${li}`} style={{ background: ai === 1 ? C.paper : '#fcfdff' }}>
          {first && <>
            <td rowSpan={6} style={{ ...td, ...setEdge, fontWeight: 800, fontSize: 14, color: C.blue }}>
              {c.registerNo ?? <span style={{ color: C.ink3, fontWeight: 600, fontSize: 11 }} title="Not numbered in the register yet">—</span>}
            </td>
            <td rowSpan={6} style={{ ...td, ...setEdge }}>{formatDate(c.castDate)}</td>
            <td rowSpan={6} style={{ ...td, ...setEdge, whiteSpace: 'normal' }}>
              {/* Non-breaking hyphens: "P-01" is one mark, not a place to wrap. */}
              <div style={{ fontWeight: 600 }}>{(c.pourLocation || '—').replace(/-/g, '\u2011')}</div>
              <div style={{ fontSize: 11, color: C.ink3 }}>{[c.structureElement, c.sampleCode].filter(Boolean).join(' · ')}</div>
            </td>
            <td rowSpan={6} style={{ ...td, ...setEdge, fontWeight: 700 }}>
              {c.grade}
              {fck != null && <div style={{ fontSize: 10, color: C.ink3, fontWeight: 500 }}>fck {fck}</div>}
            </td>
          </>}
          {li === 0 && (
            <td rowSpan={3} style={block({ whiteSpace: 'normal' })}>
              <div style={{ fontSize: 10, fontWeight: 700, color: C.ink3 }}>{a.age === '7d' ? '7-DAY' : '28-DAY'}</div>
              {tested ? <>
                {formatDate(a.broke as string)}
                {(() => {
                  const problem = calibrationProblem(a.age === '7d' ? c.ctm?.break7d : c.ctm?.break28d)
                  return problem && <div style={{ marginTop: 3, fontSize: 10, fontWeight: 700, color: C.amber }} title={problem}>⚠ CTM not verified</div>
                })()}
              </> : (
                <>
                  <div style={{ fontSize: 11, color: C.ink2 }}>Due {a.due ? formatDate(a.due) : '—'}</div>
                  <button type="button" onClick={() => onRecord(a.age, c)}
                    style={{ marginTop: 4, padding: '2px 8px', fontSize: 10, fontWeight: 700, color: C.blue, background: '#eff6ff', border: '1px solid #bfdbfe', borderRadius: 5, cursor: 'pointer' }}>
                    + Record
                  </button>
                </>
              )}
            </td>
          )}
          <td style={cell({ textAlign: 'right' })}>{l.weightG != null ? l.weightG : tested && l.loadKn != null ? <Blank /> : ''}</td>
          <td style={cell({ textAlign: 'right' })}>{l.weightG != null ? <Density g={l.densityGcc} /> : ''}</td>
          {li === 0 && <td rowSpan={3} style={block({ textAlign: 'right' })}>{tested ? ageDays(c.castDate, a.broke) : ''}</td>}
          <td style={cell({ textAlign: 'right' })}>{l.loadKn != null ? l.loadKn : ''}</td>
          <td style={cell({ textAlign: 'right' })}>{num2(l.strengthNmm2, 2)}</td>
          {li === 0 && (
            <td rowSpan={3} style={block({ textAlign: 'right', fontWeight: 800, fontSize: 13, color: a.age === '28d' && a.avg != null ? (badge.color || C.ink) : C.ink })}>
              {num2(a.avg, 2)}
            </td>
          )}
          {li === 0 && <td rowSpan={3} style={block()}>
            <SignCell who="KIPL" tested={tested} busy={busy} signed={!!c[a.kipl]} onToggle={() => onSign(c, a.kipl, !c[a.kipl])} />
          </td>}
          {li === 0 && <td rowSpan={3} style={block()}>
            <SignCell who="UEED" tested={tested} busy={busy} signed={!!c[a.ueed]} onToggle={() => onSign(c, a.ueed, !c[a.ueed])} />
          </td>}
          {first && <>
            <td rowSpan={6} style={{ ...td, ...setEdge, whiteSpace: 'normal', maxWidth: 260 }}>
              <span style={{ display: 'inline-flex', padding: '2px 8px', borderRadius: 999, fontSize: 10, fontWeight: 700, background: badge.bg, color: badge.color, border: '1.5px solid ' + badge.border }}>
                {badge.label}
              </span>
              {c.remarks && <div style={{ fontSize: 11, color: C.ink2, marginTop: 4, whiteSpace: 'pre-line' }}>{c.remarks}</div>}
              {c.technicianName && <div style={{ fontSize: 10, color: C.ink3, marginTop: 2 }}>Tested by {c.technicianName}</div>}
            </td>
            <td rowSpan={6} style={{ ...td, ...setEdge, borderRight: 'none' }}>
              <div style={{ display: 'flex', flexDirection: 'column', gap: 6 }}>
                <button type="button" onClick={() => onEdit(c)} title="S.No, cube weights and signatures"
                  style={{ padding: '4px 8px', fontSize: 11, color: C.blue, background: 'none', border: '1px solid #bfdbfe', borderRadius: 6, cursor: 'pointer' }}>
                  <PencilSimple size={12} />
                </button>
                <button type="button" onClick={() => onDelete(c)} title="Delete this set"
                  style={{ padding: '4px 8px', fontSize: 11, color: C.red, background: 'none', border: '1px solid #fecaca', borderRadius: 6, cursor: 'pointer' }}>
                  <Trash size={12} />
                </button>
              </div>
            </td>
          </>}
        </tr>,
      )
    })
  })
  return <>{out}</>
}

/** Cube weights in grams, one per load, with the density as it is typed. */
export function WeightInput({ label, value, onChange, disabled }: { label: string; value: string; onChange: (v: string) => void; disabled?: boolean }) {
  const { grams, error } = parseWeight(value)
  return (
    <div>
      <Input label={label} type="number" placeholder="e.g. 8240" value={value} disabled={disabled} onChange={e => onChange(e.target.value)} />
      {error
        ? <span style={{ fontSize: 11, color: C.red, marginTop: 2, display: 'block' }}>{error}</span>
        : grams != null && <span style={{ fontSize: 11, color: C.ink3, marginTop: 2, display: 'block' }}>= {densityGcc(grams)?.toFixed(3)} g/cm³</span>}
    </div>
  )
}

function Check({ label, checked, onChange, disabled }: { label: string; checked: boolean; onChange: (v: boolean) => void; disabled?: boolean }) {
  return (
    <label style={{ display: 'inline-flex', alignItems: 'center', gap: 6, fontSize: 12, color: disabled ? C.ink3 : C.ink, cursor: disabled ? 'default' : 'pointer' }}>
      <input type="checkbox" checked={checked} disabled={disabled} onChange={e => onChange(e.target.checked)} />
      {label}
    </label>
  )
}

/** The two signature boxes for one day's line. */
export function SignBoxes({ kipl, ueed, onKipl, onUeed, disabled }: {
  kipl: boolean; ueed: boolean; onKipl: (v: boolean) => void; onUeed: (v: boolean) => void; disabled?: boolean
}) {
  return (
    <div style={{ display: 'flex', gap: 18, flexWrap: 'wrap' }}>
      <Check label="Signed by KIPL" checked={kipl} onChange={onKipl} disabled={disabled} />
      <Check label="Countersigned by UEED" checked={ueed} onChange={onUeed} disabled={disabled} />
    </div>
  )
}

/**
 * S.No, weights and signatures on a set already logged: how the book's
 * columns get filled in for sets crushed before the app had them. None of
 * it changes a strength or a verdict.
 */
export function RegisterEntryModal({ cube, saving, onClose, onSave, onProblems }: {
  cube: CubeRow | null
  saving: boolean
  onClose: () => void
  onSave: (id: string, payload: ReturnType<typeof registerEntryPayload>) => void
  onProblems: (problems: string[]) => void
}) {
  const [form, setForm] = useState<RegisterEntryForm | null>(null)
  const [forId, setForId] = useState<string | null>(null)
  if (cube && forId !== cube.id) { setForId(cube.id); setForm(registerEntryForm(cube)) }
  if (!cube && forId !== null) { setForId(null); setForm(null) }
  const f = form

  const ageBlock = (age: '7d' | '28d') => {
    if (!cube || !f) return null
    const tested = age === '7d' ? !!cube.break7dDate : !!cube.break28dDate
    const lines = registerLines(cube, age)
    const key = age === '7d' ? 'weights7dG' : 'weights28dG'
    return (
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, padding: '10px 12px', border: '1px solid ' + C.rule, borderRadius: 10 }}>
        <div style={{ fontSize: 12, fontWeight: 700 }}>
          {age === '7d' ? '7-day' : '28-day'} test {tested ? `· ${formatDate((age === '7d' ? cube.break7dDate : cube.break28dDate) as string)}` : '· not crushed yet'}
        </div>
        {tested ? <>
          <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(150px, 1fr))', gap: 10 }}>
            {lines.map((l, i) => (
              <WeightInput key={i} label={`Cube ${i + 1} weight (g)${l.loadKn != null ? ` · ${l.loadKn} kN` : ''}`} value={f[key][i]} disabled={l.loadKn == null}
                onChange={v => setForm(p => p && ({ ...p, [key]: p[key].map((x, j) => (j === i ? v : x)) }))} />
            ))}
          </div>
          <SignBoxes
            kipl={age === '7d' ? f.signedKipl7d : f.signedKipl28d}
            ueed={age === '7d' ? f.signedUeed7d : f.signedUeed28d}
            onKipl={v => setForm(p => p && ({ ...p, [age === '7d' ? 'signedKipl7d' : 'signedKipl28d']: v }))}
            onUeed={v => setForm(p => p && ({ ...p, [age === '7d' ? 'signedUeed7d' : 'signedUeed28d']: v }))} />
        </> : <div style={{ fontSize: 11, color: C.ink3 }}>Weights and signatures go in when the cubes are crushed.</div>}
      </div>
    )
  }

  return (
    <Modal open={!!cube} onClose={onClose} title="Register entry" width={620}
      footer={<>
        <Button variant="ghost" onClick={onClose}>Cancel</Button>
        <Button variant="primary" loading={saving} onClick={() => {
          if (!cube || !f) return
          const problems = registerEntryProblems(cube, f)
          if (problems.length) { onProblems(problems); return }
          onSave(cube.id, registerEntryPayload(cube, f))
        }}>Save entry</Button>
      </>}>
      {cube && f && (
        <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
          <div style={{ fontSize: 12, color: C.ink2 }}>
            {cube.grade} · {cube.pourLocation} · cast {formatDate(cube.castDate)}
          </div>
          <Input label="Register S.No" type="number" placeholder="as in the book, e.g. 24" value={f.registerNo}
            onChange={e => setForm(p => p && ({ ...p, registerNo: e.target.value }))} />
          {ageBlock('7d')}
          {ageBlock('28d')}
          <div style={{ fontSize: 11, color: C.ink3 }}>
            Weights in grams as the book writes them (8240), or kg (8.24). Density = weight ÷ 3375 cm³. These do not change any strength or IS 456 verdict.
          </div>
        </div>
      )}
    </Modal>
  )
}
