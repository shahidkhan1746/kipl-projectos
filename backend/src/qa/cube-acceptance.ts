/**
 * Concrete acceptance the way IS 456 judges it, not set by set.
 *
 * The register used to call a set PASSED when the mean of its three cubes
 * reached fck. IS 456 has no such test. It accepts concrete on two conditions
 * (cl. 16.1, Table 11):
 *
 *   a) the mean of each group of four non-overlapping consecutive test results
 *      reaches fck + 0.825σ (rounded to the nearest 0.5 N/mm²) or fck + 3,
 *      whichever is greater; and
 *   b) no individual test result falls below fck − 3.
 *
 * A "test result" is a sample: the mean of three cubes, and the sample is
 * invalid when any cube is more than 15% off that mean (cl. 15.4).
 *
 * So an M25 set at 25.4 MPa, which the register showed as PASSED, can belong
 * to a group that fails at 27.0 against 28.5; and a set at 23.0, which it
 * showed as FAILED, clears the individual minimum of 22.
 *
 * The figures are Table 11 as amended (one row for M15 and above). The
 * original 2000 print had +4 and −4 for M20 and above, and some site
 * documents still quote it. If the contract's QA plan names those, change
 * IS456_ACCEPTANCE: nothing else holds a number.
 */

export const IS456_ACCEPTANCE = {
  basis: 'IS 456:2000 cl. 15.4 and 16.1, Table 11 (as amended), Table 8',
  /** Table 11 col. 2: the group mean must reach at least fck + this. */
  groupMargin: 3,
  /** Table 11 col. 2: or fck + this × σ, rounded to 0.5, when that is higher. */
  sigmaFactor: 0.825,
  /** Table 11 col. 3: no test result below fck − this. */
  individualShortfall: 3,
  /** cl. 16.1: groups of four non-overlapping consecutive results. */
  groupSize: 4,
  /** cl. 15.4: a cube further than this from its sample's mean invalidates it. */
  specimenTolerance: 0.15,
  /** cl. 15.4: a sample is three specimens. */
  specimensPerSample: 3,
  /** cl. 9.2.4.1 / Table 11 note: thirty results establish σ. */
  establishedAfter: 30,
  /**
   * Table 8 note: its σ assumes weigh batching, controlled water and regular
   * checks, as at the site's own batching plant. Where site control is
   * poorer the assumed σ goes up by 1 N/mm²: set this to 1.
   */
  poorSiteControlSigma: 0,
} as const

/** Crushing area of the 150 mm cube, mm². */
const CUBE_AREA_MM2 = 22500

/**
 * Table 8: the standard deviation assumed until thirty results establish
 * one. These suppose weigh batching and controlled water (an RMC plant);
 * Table 8 adds 1 N/mm² where site control is poorer.
 */
export function assumedSigma(grade: string): number {
  const n = Number(String(grade).replace(/[^0-9.]/g, ''))
  const table8 = !Number.isFinite(n) || n <= 15 ? 3.5 : n <= 25 ? 4.0 : 5.0
  return table8 + IS456_ACCEPTANCE.poorSiteControlSigma
}

export type SampleStatus =
  | 'complies'          // in a complete group that met its mean, and itself above the individual minimum
  | 'group_fails'       // its group of four missed the mean
  | 'below_individual'  // itself below fck − 3: the batch it came from does not comply
  | 'pending'           // above the individual minimum, its group not yet four results
  | 'invalid'           // a cube more than 15% off the mean (cl. 15.4): not a test result
  | 'incomplete'        // fewer than three cubes crushed: not a test result

export interface SampleAcceptance {
  status: SampleStatus
  /** The test result, MPa: the mean of the three cubes. Null when not a valid sample. */
  result: number | null
  /** The group this result falls in, numbered from 1 within its grade. */
  group: number | null
  /** How many results that group holds so far, 1 to 4. */
  groupFilled: number | null
  /** That group's mean so far, MPa. */
  groupMean: number | null
}

export interface GroupAcceptance {
  number: number
  sampleIds: string[]
  mean: number
  complete: boolean
  /** Null until the group has four results. */
  complies: boolean | null
}

export interface GradeAcceptance {
  grade: string
  fck: number
  sigma: number
  /** 'assumed' from Table 8, or 'established' from this grade's own results. */
  sigmaSource: 'assumed' | 'established'
  /** Valid test results so far for this grade. */
  results: number
  /** The least each group of four may average, MPa. */
  groupMinMean: number
  /** The least any single result may be, MPa. */
  individualMin: number
  groups: GroupAcceptance[]
  belowIndividual: number
  invalid: number
  incomplete: number
  /**
   * 'fails' once any group or any single result falls short; 'complies' when
   * at least one group of four is in and nothing has; 'pending' before the
   * first group of four.
   */
  verdict: 'complies' | 'fails' | 'pending'
}

export interface AcceptanceReport {
  basis: string
  grades: GradeAcceptance[]
  bySample: Record<string, SampleAcceptance>
}

/** The columns acceptance reads, as the cube register stores them. */
export interface AcceptanceRow {
  id: string
  grade: string
  fckRequiredMpa: number | string
  castDate: string
  sampleCode?: string | null
  createdAt?: Date | string | null
  load28d1Kn?: number | string | null
  load28d2Kn?: number | string | null
  load28d3Kn?: number | string | null
}

const round2 = (x: number) => Math.round(x * 100) / 100
const roundHalf = (x: number) => Math.round(x * 2) / 2

function loads28(row: AcceptanceRow): number[] {
  return [row.load28d1Kn, row.load28d2Kn, row.load28d3Kn]
    .map(v => (v === null || v === undefined || v === '' ? NaN : Number(v)))
    .filter(v => Number.isFinite(v) && v > 0)
}

/** IS 456 9.2.4.1: the sample standard deviation of the results. */
function standardDeviation(values: number[]): number {
  const mean = values.reduce((a, b) => a + b, 0) / values.length
  const variance = values.reduce((a, b) => a + (b - mean) ** 2, 0) / (values.length - 1)
  return Math.sqrt(variance)
}

function castOrder(a: AcceptanceRow, b: AcceptanceRow): number {
  if (a.castDate !== b.castDate) return a.castDate < b.castDate ? -1 : 1
  const ta = a.createdAt ? new Date(a.createdAt).getTime() : 0
  const tb = b.createdAt ? new Date(b.createdAt).getTime() : 0
  if (ta !== tb) return ta - tb
  return String(a.sampleCode ?? '').localeCompare(String(b.sampleCode ?? ''))
}

/**
 * Judges every 28-day result in the register, grade by grade. Sets not yet
 * crushed at 28 days are left out; they are not results.
 */
export function cubeAcceptance(rows: AcceptanceRow[]): AcceptanceReport {
  const rules = IS456_ACCEPTANCE
  const bySample: Record<string, SampleAcceptance> = {}
  const byGrade = new Map<string, AcceptanceRow[]>()

  for (const row of rows) {
    if (loads28(row).length === 0) continue
    const list = byGrade.get(row.grade) ?? []
    list.push(row)
    byGrade.set(row.grade, list)
  }

  const grades: GradeAcceptance[] = []
  for (const [grade, list] of [...byGrade.entries()].sort(([a], [b]) => a.localeCompare(b, undefined, { numeric: true }))) {
    list.sort(castOrder)
    const fck = Number(list[0].fckRequiredMpa) || 0
    const valid: { row: AcceptanceRow; result: number }[] = []
    let invalid = 0
    let incomplete = 0

    for (const row of list) {
      const loads = loads28(row)
      if (loads.length < rules.specimensPerSample) {
        incomplete++
        bySample[row.id] = { status: 'incomplete', result: null, group: null, groupFilled: null, groupMean: null }
        continue
      }
      // The same rounding the register stores, so the figures agree.
      const strengths = loads.map(l => round2((l * 1000) / CUBE_AREA_MM2))
      const mean = strengths.reduce((a, b) => a + b, 0) / strengths.length
      if (mean <= 0 || strengths.some(s => Math.abs(s - mean) / mean > rules.specimenTolerance)) {
        invalid++
        bySample[row.id] = { status: 'invalid', result: null, group: null, groupFilled: null, groupMean: null }
        continue
      }
      valid.push({ row, result: round2(mean) })
    }

    const established = valid.length >= rules.establishedAfter
    const sigma = established ? round2(standardDeviation(valid.map(v => v.result))) : assumedSigma(grade)
    const groupMinMean = round2(fck + Math.max(roundHalf(rules.sigmaFactor * sigma), rules.groupMargin))
    const individualMin = round2(fck - rules.individualShortfall)

    const groups: GroupAcceptance[] = []
    let belowIndividual = 0
    for (let start = 0; start < valid.length; start += rules.groupSize) {
      const members = valid.slice(start, start + rules.groupSize)
      const mean = round2(members.reduce((a, m) => a + m.result, 0) / members.length)
      const complete = members.length === rules.groupSize
      const complies = complete ? mean >= groupMinMean : null
      const number = groups.length + 1
      groups.push({ number, sampleIds: members.map(m => m.row.id), mean, complete, complies })

      for (const m of members) {
        const below = m.result < individualMin
        if (below) belowIndividual++
        const status: SampleStatus = below
          ? 'below_individual'
          : !complete
            ? 'pending'
            : complies
              ? 'complies'
              : 'group_fails'
        bySample[m.row.id] = { status, result: m.result, group: number, groupFilled: members.length, groupMean: mean }
      }
    }

    const failed = belowIndividual > 0 || groups.some(g => g.complies === false)
    const anyComplete = groups.some(g => g.complete)
    grades.push({
      grade,
      fck,
      sigma,
      sigmaSource: established ? 'established' : 'assumed',
      results: valid.length,
      groupMinMean,
      individualMin,
      groups,
      belowIndividual,
      invalid,
      incomplete,
      verdict: failed ? 'fails' : anyComplete ? 'complies' : 'pending',
    })
  }

  return { basis: rules.basis, grades, bySample }
}
