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

const numOrNull = (v: unknown): number | null => {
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
