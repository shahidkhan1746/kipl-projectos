/**
 * A cube set from the concrete cube register as text for the AI vault, so
 * "what did the Blower Room piles give at 28 days?" or "which sets has UEED
 * not signed?" finds the line and its figures, cube by cube, as the book
 * writes them.
 */
import { longDate } from '../vsc/vsc-summary'
import { registerCubes, RegisterCube } from './cube-register'

/** A qa_cube_tests row as SELECT * returns it (decimals arrive as strings). */
export interface CubeTestRow {
  id: string
  project_id: string | null
  register_no: number | null
  sample_code: string
  pour_location: string
  structure_element: string | null
  grade: string
  fck_required_mpa: string | number | null
  cast_date: string | Date
  slump_mm?: string | number | null
  test_7d_date: string | Date | null
  break_7d_date: string | Date | null
  load_7d_1_kn: string | number | null
  load_7d_2_kn: string | number | null
  load_7d_3_kn: string | number | null
  weight_7d_1_g?: string | number | null
  weight_7d_2_g?: string | number | null
  weight_7d_3_g?: string | number | null
  avg_strength_7d_mpa: string | number | null
  predicted_28d_mpa?: string | number | null
  status_7d: string | null
  test_28d_date: string | Date | null
  break_28d_date: string | Date | null
  load_28d_1_kn: string | number | null
  load_28d_2_kn: string | number | null
  load_28d_3_kn: string | number | null
  weight_28d_1_g?: string | number | null
  weight_28d_2_g?: string | number | null
  weight_28d_3_g?: string | number | null
  avg_strength_28d_mpa: string | number | null
  status_28d: string | null
  overall_status: string | null
  signed_kipl_7d?: boolean | null
  signed_ueed_7d?: boolean | null
  signed_kipl_28d?: boolean | null
  signed_ueed_28d?: boolean | null
  technician_name?: string | null
  remarks?: string | null
}

export interface CubeDoc { sourceId: string; sourceType: 'cube_test'; sourceName: string; text: string; projectId: string | null }

/** A date column comes back as a Date at local midnight; take the calendar date, not the UTC one. */
function isoDate(d: string | Date | null | undefined): string | null {
  if (d == null || d === '') return null
  if (typeof d === 'string') return d.slice(0, 10)
  const p = (n: number) => String(n).padStart(2, '0')
  return `${d.getFullYear()}-${p(d.getMonth() + 1)}-${p(d.getDate())}`
}

const days = (from: string, to: string) => Math.round((Date.parse(to) - Date.parse(from)) / 86_400_000)

const fixed = (v: unknown, dp: number) => {
  const n = Number(v)
  return v == null || v === '' || !Number.isFinite(n) ? null : n.toFixed(dp)
}

function cubeLine(c: RegisterCube): string | null {
  if (c.loadKn == null) return null
  const w = c.weightG != null ? `weight ${c.weightG} g, density ${c.densityGcc?.toFixed(3)} g/cm³, ` : ''
  return `  Cube ${c.n}: ${w}failure load ${c.loadKn} kN, compressive strength ${c.strengthNmm2?.toFixed(2)} N/mm²`
}

function signatures(kipl?: boolean | null, ueed?: boolean | null): string {
  if (kipl && ueed) return 'Signed by KIPL and UEED.'
  if (kipl) return 'Signed by KIPL; UEED has not countersigned.'
  if (ueed) return 'Signed by UEED; KIPL has not signed.'
  return 'Not signed by KIPL or UEED.'
}

function age(
  label: string,
  castDate: string,
  dueDate: string | null,
  breakDate: string | null,
  cubes: RegisterCube[],
  avg: unknown,
  status: string | null,
  kipl?: boolean | null,
  ueed?: boolean | null,
): string[] {
  const lines = cubes.map(cubeLine).filter((l): l is string => !!l)
  if (!breakDate || !lines.length) return [`${label} test: due ${dueDate ? longDate(dueDate) : 'not set'}, not yet tested.`]
  const mean = fixed(avg, 2)
  return [
    `${label} test on ${longDate(breakDate)} (age ${days(castDate, breakDate)} days):`,
    ...lines,
    `  Average compressive strength ${mean ?? 'not recorded'} N/mm²${status ? `; status ${status}` : ''}. ${signatures(kipl, ueed)}`,
  ]
}

export function cubeDoc(r: CubeTestRow): CubeDoc {
  const cast = isoDate(r.cast_date) as string
  const sno = r.register_no != null ? `S.No ${r.register_no}` : `sample ${r.sample_code}`
  const fck = fixed(r.fck_required_mpa, 0)
  const cubes7 = registerCubes([r.load_7d_1_kn, r.load_7d_2_kn, r.load_7d_3_kn], [r.weight_7d_1_g, r.weight_7d_2_g, r.weight_7d_3_g])
  const cubes28 = registerCubes([r.load_28d_1_kn, r.load_28d_2_kn, r.load_28d_3_kn], [r.weight_28d_1_g, r.weight_28d_2_g, r.weight_28d_3_g])
  const predicted = fixed(r.predicted_28d_mpa, 2)
  const lines = [
    `Concrete cube register ${sno}${r.register_no != null ? ` (sample code ${r.sample_code})` : ''}: ${r.grade} cast on ${longDate(cast)} at ${r.pour_location}${r.structure_element ? ` (${r.structure_element})` : ''}.`,
    `Characteristic strength fck ${fck ?? r.grade.replace(/\D/g, '')} N/mm². 150 mm cubes: density = weight / 3375 cm³, strength = load / 22.5 (kN to N/mm² over 22,500 mm²).${r.slump_mm != null && r.slump_mm !== '' ? ` Slump ${fixed(r.slump_mm, 0)} mm.` : ''}`,
    '',
    ...age('7-day', cast, isoDate(r.test_7d_date), isoDate(r.break_7d_date), cubes7, r.avg_strength_7d_mpa, r.status_7d, r.signed_kipl_7d, r.signed_ueed_7d),
    ...(predicted && !isoDate(r.break_28d_date) ? [`  Predicted 28-day strength from the 7-day result: ${predicted} N/mm².`] : []),
    ...age('28-day', cast, isoDate(r.test_28d_date), isoDate(r.break_28d_date), cubes28, r.avg_strength_28d_mpa, r.status_28d, r.signed_kipl_28d, r.signed_ueed_28d),
    '',
    `Overall status: ${r.overall_status || 'CAST'}.${r.technician_name ? ` Tested by: ${r.technician_name}.` : ''}`,
  ]
  if (r.remarks && r.remarks.trim()) lines.push(`Remarks: ${r.remarks.trim()}`)
  return {
    sourceId: `cube_${r.id}`,
    sourceType: 'cube_test',
    sourceName: `Cube register ${sno}: ${r.grade} ${r.pour_location} (cast ${cast})`,
    text: lines.join('\n').trim(),
    projectId: r.project_id || null,
  }
}
