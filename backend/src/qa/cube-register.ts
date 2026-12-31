/**
 * The handwritten cube register's columns, cube by cube.
 *
 * For each cube crushed the book has: weight, density, failure load and
 * compressive strength, then the average strength of the three. For a 150 mm
 * cube:
 *
 *   density  = weight / volume = grams / 3375 cm³  (8240 g → 2.441 g/cm³)
 *   strength = load / area     = kN × 1000 / 22500 mm²  (510 kN → 22.67 N/mm²)
 *
 * which is why the book divides the load by 22.5. Density is not part of the
 * IS 456 acceptance test; it is the register's check that a cube was properly
 * compacted and full size (normal concrete is about 2.35 to 2.55 g/cm³).
 */

/** A 150 mm cube: 15 × 15 × 15 cm. */
export const CUBE_VOLUME_CM3 = 3375
/** Its crushing face: 150 × 150 mm. */
export const CUBE_AREA_MM2 = 22500

/**
 * A 150 mm concrete cube weighs about 7.5 to 9 kg. Anything outside these
 * bounds is a typing slip (a digit lost or doubled), not a cube.
 */
export const CUBE_WEIGHT_MIN_G = 5000
export const CUBE_WEIGHT_MAX_G = 12000

const round = (n: number, dp: number) => Math.round(n * 10 ** dp) / 10 ** dp

/**
 * A weight as typed: grams, as the register writes it (8240), or kilograms
 * (8.24). No cube weighs under 50 g or over 50 kg, so the two cannot be
 * confused. Null when blank; throws when it cannot be a cube's weight.
 */
export function weightGrams(value: unknown): number | null {
  if (value === null || value === undefined || value === '') return null
  const n = Number(value)
  if (!Number.isFinite(n) || n <= 0) throw new RangeError(`"${String(value)}" is not a weight`)
  const g = round(n < 50 ? n * 1000 : n, 1)
  if (g < CUBE_WEIGHT_MIN_G || g > CUBE_WEIGHT_MAX_G) {
    throw new RangeError(`${g} g is not the weight of a 150 mm cube (expected ${CUBE_WEIGHT_MIN_G}–${CUBE_WEIGHT_MAX_G} g)`)
  }
  return g
}

/** g/cm³, to three places as the register writes it. */
export function densityGcc(weightG: number | null | undefined): number | null {
  if (weightG == null || !(weightG > 0)) return null
  return round(weightG / CUBE_VOLUME_CM3, 3)
}

/** N/mm², to two places. */
export function strengthNmm2(loadKn: number | null | undefined): number | null {
  if (loadKn == null || !(loadKn > 0)) return null
  return round((loadKn * 1000) / CUBE_AREA_MM2, 2)
}

export interface RegisterCube {
  /** 1, 2 or 3: the cube's line in the register. */
  n: number
  weightG: number | null
  densityGcc: number | null
  loadKn: number | null
  strengthNmm2: number | null
}

export const numOrNull = (v: unknown): number | null => {
  if (v === null || v === undefined || v === '') return null
  const n = Number(v)
  return Number.isFinite(n) ? n : null
}

/** The three lines for one age, from the stored columns (decimals arrive as strings). */
export function registerCubes(loads: unknown[], weights: unknown[]): RegisterCube[] {
  return [0, 1, 2].map(i => {
    const loadKn = numOrNull(loads[i])
    const weightG = numOrNull(weights[i])
    return { n: i + 1, weightG, densityGcc: densityGcc(weightG), loadKn, strengthNmm2: strengthNmm2(loadKn) }
  })
}

/**
 * Pairs each crushing load with its cube's weight before blanks are dropped,
 * so a blank second load does not move the third cube's weight onto the
 * second. Returns the cubes actually crushed, in order.
 */
export function crushedCubes(loads: unknown[] = [], weights: unknown[] = []): { loadKn: number; weightG: number | null }[] {
  const out: { loadKn: number; weightG: number | null }[] = []
  const n = Math.max(loads.length, weights.length)
  for (let i = 0; i < n; i++) {
    const load = numOrNull(loads[i])
    const weight = weightGrams(weights[i])
    if (load == null || load <= 0) {
      if (weight != null) throw new RangeError(`Cube ${i + 1} has a weight but no crushing load`)
      continue
    }
    out.push({ loadKn: load, weightG: weight })
  }
  return out
}

/**
 * A yes or no from a request body: true or false, or the "true"/"false" and
 * 1/0 that a form field or the app's offline queue can carry. Anything else is
 * an error, never taken as yes (Boolean("false") is true, which once marked a
 * line signed). Undefined or null: the request did not say.
 */
export function requestFlag(value: unknown): boolean | undefined {
  if (value === undefined || value === null) return undefined
  if (value === true || value === 'true' || value === 1 || value === '1') return true
  if (value === false || value === 'false' || value === 0 || value === '0') return false
  throw new RangeError(`must be true or false, not "${String(value)}"`)
}

/** One day's line in the register: up to three loads (kN), their weights (g), the day crushed. */
export interface BreakLine {
  loadsKn: (number | null)[]
  weightsG: (number | null)[]
  date: string | null
}

/**
 * Equal as the register's columns hold them: loads to 0.01 kN, weights to
 * 0.1 g. A replayed 510.123 kN is the 510.12 stored, not a correction.
 */
const sameAt = (dp: number) => (a: number | null, b: number | null) =>
  a == null ? b == null : b != null && Math.round(a * 10 ** dp) === Math.round(b * 10 ** dp)
const sameLoad = sameAt(2)
const sameWeight = sameAt(1)

/**
 * The line a break leaves in the register, as a first entry or a correction.
 *
 * A correction keeps what it does not restate: the weights, taken before the
 * crush, so a mistyped load leaves them as they were (unless the number of
 * cubes changed, and they can no longer be matched to theirs), and the day the
 * cubes were crushed.
 *
 * A signature is against the numbers it was given on. When a correction
 * changes the line, `changed` is true and the day's KIPL and UEED signatures
 * no longer stand, whatever the request carried: the forms open with the old
 * ticks still set. The corrected line is signed again.
 */
export function breakLine(
  before: BreakLine | null,
  crushed: { loadKn: number; weightG: number | null }[],
  weightsSent: boolean,
  date: string,
): { line: BreakLine; changed: boolean } {
  const at = <T>(list: T[], i: number) => list[i] ?? null
  const loadsKn = [0, 1, 2].map(i => crushed[i]?.loadKn ?? null)
  const recorded = before?.date ? before : null
  const sameCount = recorded != null && recorded.loadsKn.filter(l => l != null && l > 0).length === crushed.length
  const weightsG = recorded && !weightsSent && sameCount
    ? [0, 1, 2].map(i => (i < crushed.length ? at(recorded.weightsG, i) : null))
    : [0, 1, 2].map(i => crushed[i]?.weightG ?? null)
  const line = { loadsKn, weightsG, date }
  const changed = recorded != null && (
    recorded.date !== date ||
    loadsKn.some((l, i) => !sameLoad(l, at(recorded.loadsKn, i))) ||
    weightsG.some((w, i) => !sameWeight(w, at(recorded.weightsG, i)))
  )
  return { line, changed }
}
