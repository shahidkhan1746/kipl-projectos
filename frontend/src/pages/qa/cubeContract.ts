/**
 * The wire contract for the concrete cube register.
 *
 * The form and the API were built against different field names — every one of
 * them, in both directions. The form sent {sampleNo, structure, location,
 * loadsKn} and the server wanted {sampleCode, structureElement, pourLocation,
 * loads7dKn}; the table read {status, dueDate7d, actual7dStrengthMpa} and the
 * server sent {stage, test7dDate, avgStrength7dMpa}. Nothing matched, so the
 * tab could not render a row and the form could not save one.
 *
 * Keeping the mapping here, rather than inline in the JSX, is what lets it be
 * tested — which is the part that was missing.
 */

/** Crushing area of the standard 150 x 150 mm cube, in mm². */
export const CUBE_AREA_MM2 = 22500
/** Its volume, cm³: the register's density is weight / 3375 (8240 g → 2.441). */
export const CUBE_VOLUME_CM3 = 3375
/** A 150 mm cube weighs 7.5 to 9 kg; outside these a digit was lost or doubled. */
export const CUBE_WEIGHT_MIN_G = 5000
export const CUBE_WEIGHT_MAX_G = 12000

export type CubeStage = 'CAST' | '7D_DUE' | '7D_TESTED' | '28D_DUE' | 'PASSED' | 'FAILED'

/** A row as GET /qa/cube-tests sends it. */
export interface CubeRow {
  id: string
  sampleCode?: string
  pourLocation?: string
  structureElement?: string
  grade: string
  cementType?: string
  castDate: string
  fckRequiredMpa: number | string
  /** Due dates: cast + 7 and cast + 28. */
  test7dDate?: string | null
  test28dDate?: string | null
  /** When the cube was actually crushed. */
  break7dDate?: string | null
  break28dDate?: string | null
  load7d1Kn?: number | string | null
  load7d2Kn?: number | string | null
  load7d3Kn?: number | string | null
  load28d1Kn?: number | string | null
  load28d2Kn?: number | string | null
  load28d3Kn?: number | string | null
  avgStrength7dMpa?: number | string | null
  avgStrength28dMpa?: number | string | null
  predicted28dMpa?: number | string | null
  cementBrand?: string | null
  waterCementRatio?: number | string | null
  slumpMm?: number | string | null
  /** Derived server-side by cubeStage(); see backend/src/qa/cube-status.ts. */
  stage: CubeStage
  atRisk: boolean
  /** IS 456 verdict on its 28-day result; null until crushed at 28 days. */
  acceptance?: SampleAcceptance | null
  technicianName?: string | null
  remarks?: string | null
  /** The handwritten register's S.No for this set. */
  registerNo?: number | null
  /** Each cube's weight before crushing, grams, in the order of the loads. */
  weight7d1G?: number | string | null
  weight7d2G?: number | string | null
  weight7d3G?: number | string | null
  weight28d1G?: number | string | null
  weight28d2G?: number | string | null
  weight28d3G?: number | string | null
  /** The register's signature columns, per day of testing. */
  signedKipl7d?: boolean
  signedUeed7d?: boolean
  signedKipl28d?: boolean
  signedUeed28d?: boolean
  /** The register's lines, worked out by the server; absent from an older one. */
  register?: { cubes7d: RegisterCube[]; cubes28d: RegisterCube[] }
  /** Whether the site CTM was in calibration on each break day; null before the break. */
  ctm?: { break7d: CalibrationCheck | null; break28d: CalibrationCheck | null }
}

/** The grades this project pours: the cast forms offer these. */
export const PROJECT_GRADES = ['M25', 'M30'] as const

export type CalibrationStatus = 'valid' | 'expired' | 'before_first' | 'none'

export interface Calibration {
  id: string
  calibratedOn: string
  validUntil: string
  agency?: string | null
  certificateNo?: string | null
  certificateUrl?: string | null
  remarks?: string | null
  recordedByName?: string | null
}

export interface CalibrationCheck {
  status: CalibrationStatus
  calibration: Calibration | null
}

/** The site lab's compression testing machine, as GET /qa/equipment sends it. */
export interface LabMachine {
  id: string
  kind: string
  name: string
  make?: string | null
  model?: string | null
  serialNo?: string | null
  capacityKn?: number | string | null
  location?: string | null
  active: boolean
  calibrations: Calibration[]
  now: CalibrationCheck & { daysLeft: number | null; level: 'ok' | 'due' | 'expired' | 'none' }
}

/** A break on a machine out of calibration, in words; null when it was in calibration or not crushed. */
export function calibrationProblem(check: CalibrationCheck | null | undefined): string | null {
  if (!check) return null
  switch (check.status) {
    case 'valid': return null
    case 'expired': return `CTM calibration had run out (${check.calibration?.validUntil})`
    case 'before_first': return `Before the CTM's first calibration (${check.calibration?.calibratedOn})`
    case 'none': return 'No CTM calibration recorded'
  }
}

/** One line of the register: a cube as weighed and crushed. */
export interface RegisterCube {
  /** 1, 2 or 3. */
  n: number
  weightG: number | null
  densityGcc: number | null
  loadKn: number | null
  strengthNmm2: number | null
}

/**
 * IS 456 acceptance, worked out by the server over the whole register
 * (backend/src/qa/cube-acceptance.ts). A set is not judged on its own: its
 * result counts toward a group of four per grade, and must itself clear
 * fck − 3.
 */
export type SampleStatus = 'complies' | 'group_fails' | 'below_individual' | 'pending' | 'invalid' | 'incomplete'

export interface SampleAcceptance {
  status: SampleStatus
  result: number | null
  group: number | null
  groupFilled: number | null
  groupMean: number | null
}

export interface GroupAcceptance {
  number: number
  sampleIds: string[]
  mean: number
  complete: boolean
  complies: boolean | null
}

export interface GradeAcceptance {
  grade: string
  fck: number
  sigma: number
  sigmaSource: 'assumed' | 'established'
  results: number
  groupMinMean: number
  individualMin: number
  groups: GroupAcceptance[]
  belowIndividual: number
  invalid: number
  incomplete: number
  verdict: 'complies' | 'fails' | 'pending'
}

/** The grades out of GET /qa/cube-tests, or none from an older server. */
export function acceptanceGrades(payload: unknown): GradeAcceptance[] {
  const grades = (payload as { acceptance?: { grades?: unknown } } | null)?.acceptance?.grades
  return Array.isArray(grades) ? (grades as GradeAcceptance[]) : []
}

export type Tone = 'good' | 'bad' | 'warn' | 'info'

/** What a crushed set's badge says, in words, and its colour. */
export function acceptanceBadge(a: SampleAcceptance, individualMin?: number): { label: string; tone: Tone } {
  switch (a.status) {
    case 'complies': return { label: 'Complies (IS 456)', tone: 'good' }
    case 'group_fails': return { label: `Group ${a.group} fails`, tone: 'bad' }
    case 'below_individual': return { label: individualMin != null ? `Below ${individualMin} MPa` : 'Below individual min', tone: 'bad' }
    case 'pending': return { label: `Group ${a.group}: ${a.groupFilled} of 4`, tone: 'info' }
    case 'invalid': return { label: 'Invalid sample', tone: 'warn' }
    case 'incomplete': return { label: 'Fewer than 3 cubes', tone: 'warn' }
  }
}

/** How σ was arrived at, for the line under each grade. */
export function sigmaNote(g: GradeAcceptance): string {
  return g.sigmaSource === 'established'
    ? `σ ${g.sigma.toFixed(2)} from ${g.results} results`
    : `σ ${g.sigma.toFixed(1)} assumed (Table 8) until 30 results; ${g.results} so far`
}

export interface CubeForm {
  castDate: string
  structure: string
  location: string
  grade: string
  mixType: string
  cementBrand: string
  cementType: string
  waterCementRatio: string
  slumpMm: string
  curingCondition: string
  cubeCount: number | string
  sampleNo: string
  supplierBatch: string
  castBy: string
  /** The register's S.No; blank for a set the book does not number. */
  registerNo?: string
}

export interface BreakForm {
  loadsKn: string[]
  /** Each cube's weight, grams as the book writes them (or kg), beside its load. */
  weightsG?: string[]
  breakDate: string
  technician: string
  notes: string
  /** The register's signature columns for this day's line. */
  signedKipl?: boolean
  signedUeed?: boolean
}

/** The form's curing options, in the words the entity stores. */
const CURING_METHODS: Record<string, string> = {
  lab_tank: 'Water Curing',
  site_cured: 'Site Curing',
  steam: 'Steam Curing',
  membrane: 'Membrane Curing',
}

/** A decimal column arrives as a string over JSON; null must stay null. */
export function num(value: unknown): number | null {
  if (value === null || value === undefined || value === '') return null
  const n = Number(value)
  return Number.isFinite(n) ? n : null
}

/** Optional numeric form field: blank means "not recorded", not zero. */
function optionalNum(value: unknown): number | undefined {
  const n = num(value)
  return n === null ? undefined : n
}

/**
 * Build the create payload.
 *
 * fckRequiredMpa is deliberately not sent: the server derives it from the grade
 * via CONCRETE_GRADE_CONFIGS, and a client-supplied target strength is how a
 * cube ends up judged against the wrong fck.
 */
export function cubeCreatePayload(form: CubeForm, projectId: string) {
  const registerNo = optionalNum(form.registerNo)
  return {
    projectId,
    // The book identifies a set by its S.No; that will do for a sample code.
    sampleCode: form.sampleNo.trim() || (registerNo != null ? registerSampleCode(registerNo) : ''),
    registerNo,
    pourLocation: form.location.trim(),
    structureElement: form.structure.trim(),
    grade: form.grade,
    cementType: form.cementType,
    castDate: form.castDate,
    batchOrMixId: form.supplierBatch.trim() || undefined,
    curingMethod: CURING_METHODS[form.curingCondition] ?? form.curingCondition,
    cementBrand: form.cementBrand.trim() || undefined,
    waterCementRatio: optionalNum(form.waterCementRatio),
    slumpMm: optionalNum(form.slumpMm),
    cubeCount: optionalNum(form.cubeCount) ?? 6,
    mixType: form.mixType,
    technicianName: form.castBy.trim() || undefined,
  }
}

/**
 * The crushing loads the operator actually entered, in kN.
 *
 * Exported so the caller can check the count (IS 456 cl. 15.2 wants three)
 * without reaching into the payload, whose loads key differs by age.
 */
export function cubeBreakLoads(form: BreakForm): number[] {
  return form.loadsKn.map(num).filter((n): n is number => n !== null && n > 0)
}

/** "REG-024" for S.No 24. */
export function registerSampleCode(registerNo: number): string {
  return `REG-${String(registerNo).padStart(3, '0')}`
}

/**
 * A weight as typed: grams as the register writes it (8240) or kilograms
 * (8.24). No cube is under 50 g or over 50 kg, so the two cannot be confused.
 * The server applies the same rule; this is so the form can say so first.
 */
export function parseWeight(value: unknown): { grams: number | null; error?: string } {
  if (value === null || value === undefined || String(value).trim() === '') return { grams: null }
  const n = Number(value)
  if (!Number.isFinite(n) || n <= 0) return { grams: null, error: `"${String(value)}" is not a weight` }
  const g = Math.round((n < 50 ? n * 1000 : n) * 10) / 10
  if (g < CUBE_WEIGHT_MIN_G || g > CUBE_WEIGHT_MAX_G) {
    return { grams: null, error: `${g} g is not a 150 mm cube (${CUBE_WEIGHT_MIN_G}–${CUBE_WEIGHT_MAX_G} g)` }
  }
  return { grams: g }
}

/** g/cm³ to three places, as the register writes it. */
export function densityGcc(weightG: number | null | undefined): number | null {
  if (weightG == null || !(weightG > 0)) return null
  return Math.round((weightG / CUBE_VOLUME_CM3) * 1000) / 1000
}

/**
 * What is wrong with the weights on a break form, cube by cube: a weight that
 * is not one, or a weight against a cube with no load. Empty when fine.
 */
export function breakFormProblems(form: BreakForm): string[] {
  const out: string[] = []
  ;(form.weightsG ?? []).forEach((w, i) => {
    const { grams, error } = parseWeight(w)
    if (error) out.push(`Cube ${i + 1}: ${error}`)
    else if (grams != null && !((num(form.loadsKn[i]) ?? 0) > 0)) out.push(`Cube ${i + 1} has a weight but no crushing load`)
  })
  return out
}

/** Build the 7-day or 28-day break payload. The loads key differs by age. */
type BreakPayloadCommon = {
  breakDate: string; technicianName: string | undefined; remarks: string | undefined
  signedKipl?: boolean; signedUeed?: boolean
}
/** The load key follows the age, so a caller that knows the age gets the right field typed. */
export function cubeBreakPayload(age: '7d', form: BreakForm): BreakPayloadCommon & { loads7dKn: number[] }
export function cubeBreakPayload(age: '28d', form: BreakForm): BreakPayloadCommon & { loads28dKn: number[] }
export function cubeBreakPayload(age: '7d' | '28d', form: BreakForm): BreakPayloadCommon & ({ loads7dKn: number[] } | { loads28dKn: number[] })
export function cubeBreakPayload(age: '7d' | '28d', form: BreakForm) {
  // Each weight stays with its own cube's load when a blank load is dropped.
  const crushed = form.loadsKn
    .map((l, i) => ({ load: num(l), weight: parseWeight(form.weightsG?.[i]).grams }))
    .filter((c): c is { load: number; weight: number | null } => c.load !== null && c.load > 0)
  const loads = crushed.map(c => c.load)
  const weights = crushed.some(c => c.weight != null) ? crushed.map(c => c.weight) : undefined
  const common: BreakPayloadCommon = {
    breakDate: form.breakDate,
    technicianName: form.technician.trim() || undefined,
    remarks: form.notes.trim() || undefined,
  }
  if (form.signedKipl !== undefined) common.signedKipl = form.signedKipl
  if (form.signedUeed !== undefined) common.signedUeed = form.signedUeed
  return age === '7d'
    ? { ...common, loads7dKn: loads, ...(weights ? { weights7dG: weights } : {}) }
    : { ...common, loads28dKn: loads, ...(weights ? { weights28dG: weights } : {}) }
}

/**
 * The register's three lines for one age. The server sends them worked out;
 * from an older server they are worked out here from the same columns.
 */
export function registerLines(row: CubeRow, age: '7d' | '28d'): RegisterCube[] {
  const sent = age === '7d' ? row.register?.cubes7d : row.register?.cubes28d
  if (Array.isArray(sent) && sent.length === 3) return sent
  const loads = age === '7d' ? [row.load7d1Kn, row.load7d2Kn, row.load7d3Kn] : [row.load28d1Kn, row.load28d2Kn, row.load28d3Kn]
  const weights = age === '7d' ? [row.weight7d1G, row.weight7d2G, row.weight7d3G] : [row.weight28d1G, row.weight28d2G, row.weight28d3G]
  return [0, 1, 2].map(i => {
    const loadKn = num(loads[i])
    const weightG = num(weights[i])
    return { n: i + 1, weightG, densityGcc: densityGcc(weightG), loadKn, strengthNmm2: loadKn != null && loadKn > 0 ? strengthMpa(loadKn) : null }
  })
}

/** The register in the book's order: by S.No, then the unnumbered sets by cast date. */
export function registerOrder(rows: CubeRow[]): CubeRow[] {
  return [...rows].sort((a, b) => {
    const an = a.registerNo ?? null, bn = b.registerNo ?? null
    if (an != null && bn != null) return an - bn
    if (an != null) return -1
    if (bn != null) return 1
    return String(a.castDate).localeCompare(String(b.castDate)) || String(a.sampleCode ?? '').localeCompare(String(b.sampleCode ?? ''))
  })
}

/** Days from casting to a test, as the register's Age column has it. */
export function ageDays(castDate: string, testDate: string | null | undefined): number | null {
  if (!testDate) return null
  const d = (Date.parse(testDate.slice(0, 10)) - Date.parse(castDate.slice(0, 10))) / 86_400_000
  return Number.isFinite(d) ? Math.round(d) : null
}

/** The register entry dialog: S.No, weights and signatures on a set already logged. */
export interface RegisterEntryForm {
  registerNo: string
  weights7dG: string[]
  weights28dG: string[]
  signedKipl7d: boolean
  signedUeed7d: boolean
  signedKipl28d: boolean
  signedUeed28d: boolean
}

export function registerEntryForm(row: CubeRow): RegisterEntryForm {
  const w = (v: unknown) => { const n = num(v); return n == null ? '' : String(n) }
  return {
    registerNo: row.registerNo != null ? String(row.registerNo) : '',
    weights7dG: [row.weight7d1G, row.weight7d2G, row.weight7d3G].map(w),
    weights28dG: [row.weight28d1G, row.weight28d2G, row.weight28d3G].map(w),
    signedKipl7d: !!row.signedKipl7d,
    signedUeed7d: !!row.signedUeed7d,
    signedKipl28d: !!row.signedKipl28d,
    signedUeed28d: !!row.signedUeed28d,
  }
}

/**
 * PATCH /qa/cube-tests/:id. An age not yet crushed sends no weights and no
 * signatures: the server would refuse both, and there is nothing to send.
 */
export function registerEntryPayload(row: CubeRow, form: RegisterEntryForm) {
  const grams = (list: string[]) => list.map(v => parseWeight(v).grams)
  const tested7 = !!row.break7dDate, tested28 = !!row.break28dDate
  return {
    registerNo: form.registerNo.trim() === '' ? null : Number(form.registerNo),
    ...(tested7 ? { weights7dG: grams(form.weights7dG), signedKipl7d: form.signedKipl7d, signedUeed7d: form.signedUeed7d } : {}),
    ...(tested28 ? { weights28dG: grams(form.weights28dG), signedKipl28d: form.signedKipl28d, signedUeed28d: form.signedUeed28d } : {}),
  }
}

/** What is wrong with a register entry before it is sent. Empty when fine. */
export function registerEntryProblems(row: CubeRow, form: RegisterEntryForm): string[] {
  const out: string[] = []
  const sno = form.registerNo.trim()
  if (sno !== '' && !(Number.isInteger(Number(sno)) && Number(sno) > 0)) out.push(`S.No must be a whole number, not "${sno}"`)
  const check = (label: string, list: string[], age: '7d' | '28d') => list.forEach((v, i) => {
    const { grams, error } = parseWeight(v)
    if (error) out.push(`${label} cube ${i + 1}: ${error}`)
    else if (grams != null && registerLines(row, age)[i].loadKn == null) out.push(`${label} cube ${i + 1} has not been crushed`)
  })
  if (row.break7dDate) check('7-day', form.weights7dG, '7d')
  if (row.break28dDate) check('28-day', form.weights28dG, '28d')
  return out
}

/** The three load columns as one list, dropping the ones never entered. */
export function cubeLoads(row: CubeRow, age: '7d' | '28d'): number[] {
  const raw = age === '7d'
    ? [row.load7d1Kn, row.load7d2Kn, row.load7d3Kn]
    : [row.load28d1Kn, row.load28d2Kn, row.load28d3Kn]
  return raw.map(num).filter((n): n is number => n !== null)
}

/** Strength in MPa from a crushing load in kN, on the 150 mm cube. */
export function strengthMpa(loadKn: number): number {
  return +((loadKn * 1000) / CUBE_AREA_MM2).toFixed(2)
}

/**
 * IS 456 Annex B: a specimen more than 15% from the set average is an outlier
 * and the set should not be accepted on it. Only checked on a full set of
 * three, and never against a zero mean.
 */
export function hasOutlier(strengths: number[]): boolean {
  if (strengths.length < 3) return false
  const mean = strengths.reduce((a, b) => a + b, 0) / strengths.length
  if (mean <= 0) return false
  return strengths.some(s => Math.abs(s - mean) / mean > 0.15)
}
