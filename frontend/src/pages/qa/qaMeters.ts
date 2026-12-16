/**
 * What the cube register's dials show. Pure, so the numbers are tested
 * without drawing a chart.
 *
 *   Strength dial, per grade: the mean of the grade's latest group of 28-day
 *   results (IS 456 judges groups of four), against the two IS 456 lines: the
 *   individual minimum fck − 3 and the group minimum fck + 0.825σ or fck + 3.
 *
 *   Calibration dial: days until the CTM's calibration runs out.
 *
 *   Countersigned: the share of crushed lines UEED has signed in the book.
 */
import { num, type CubeRow, type GradeAcceptance, type LabMachine } from './cubeContract'

export interface StrengthMeter {
  grade: string
  fck: number
  /** fck − 3: no single result below. */
  individualMin: number
  /** fck + 0.825σ or fck + 3, whichever is greater. */
  groupMin: number
  /** The latest group's mean, or null with no 28-day result yet. */
  mean: number | null
  /** Results in that group so far, of four. */
  filled: number
  group: number | null
  /** How the dial reads, in words. */
  level: 'good' | 'watch' | 'low' | 'unknown'
  /** The gauge's ends. */
  min: number
  max: number
  /** 28-day results in the register for this grade. */
  results: number
}

const fckOf = (grade: string) => Number(String(grade).replace(/[^0-9.]/g, '')) || 0

/** Table 8's assumed σ: 4 for M20–M25, 5 for M30 and above. */
function assumedSigma(fck: number) { return fck <= 15 ? 3.5 : fck <= 25 ? 4 : 5 }
const half = (n: number) => Math.round(n * 2) / 2

/** The grade's meter, from the server's acceptance where it has one; the Table 8 limits otherwise. */
export function strengthMeter(grade: string, acceptance: GradeAcceptance | undefined): StrengthMeter {
  const fck = acceptance?.fck ?? fckOf(grade)
  const individualMin = acceptance?.individualMin ?? fck - 3
  const groupMin = acceptance?.groupMinMean ?? Math.max(fck + 3, fck + half(0.825 * assumedSigma(fck)))
  const last = acceptance?.groups.length ? acceptance.groups[acceptance.groups.length - 1] : null
  const mean = last ? last.mean : null
  const level = mean == null ? 'unknown' : mean < individualMin ? 'low' : mean < groupMin ? 'watch' : 'good'
  return {
    grade, fck, individualMin, groupMin, mean, filled: last?.sampleIds.length ?? 0, group: last?.number ?? null, level,
    min: fck - 10, max: fck + 15, results: acceptance?.results ?? 0,
  }
}

/** The site CTM: the first active one. */
export function siteCtm(machines: LabMachine[]): LabMachine | null {
  return machines.find(m => m.kind === 'ctm' && m.active) ?? null
}

/** The calibration dial runs to a year. */
export const CALIBRATION_DIAL_DAYS = 365

export function calibrationMeter(ctm: LabMachine | null) {
  if (!ctm) return { level: 'none' as const, daysLeft: null, text: 'No CTM recorded', until: null }
  const now = ctm.now
  const until = now.calibration?.validUntil ?? null
  if (now.level === 'none') return { level: 'none' as const, daysLeft: null, text: 'No calibration recorded', until }
  if (now.level === 'expired') return { level: 'expired' as const, daysLeft: now.daysLeft, text: until ? `Ran out on ${until}` : 'Out of calibration', until }
  return { level: now.level, daysLeft: now.daysLeft, text: `Valid until ${until}`, until }
}

/** Crushed lines (one per set and age) and how many of them UEED and KIPL have signed. */
export function signatureShare(rows: CubeRow[]) {
  let lines = 0, ueed = 0, kipl = 0
  for (const r of rows) {
    if (r.break7dDate && num(r.avgStrength7dMpa) != null) { lines++; if (r.signedUeed7d) ueed++; if (r.signedKipl7d) kipl++ }
    if (r.break28dDate && num(r.avgStrength28dMpa) != null) { lines++; if (r.signedUeed28d) ueed++; if (r.signedKipl28d) kipl++ }
  }
  return { lines, ueed, kipl, ueedPct: lines ? Math.round((ueed / lines) * 100) : null }
}

/** Breaks crushed on a machine out of calibration, or with none recorded. */
export function uncalibratedBreaks(rows: CubeRow[]) {
  let n = 0
  for (const r of rows) {
    if (r.ctm?.break7d && r.ctm.break7d.status !== 'valid') n++
    if (r.ctm?.break28d && r.ctm.break28d.status !== 'valid') n++
  }
  return n
}

/** The lightest and heaviest density in the register, g/cm³: a quick check on compaction. */
export function densityRange(rows: CubeRow[]): { min: number; max: number; cubes: number } | null {
  const all: number[] = []
  for (const r of rows) for (const l of [...(r.register?.cubes7d ?? []), ...(r.register?.cubes28d ?? [])]) if (l.densityGcc != null) all.push(l.densityGcc)
  return all.length ? { min: Math.min(...all), max: Math.max(...all), cubes: all.length } : null
}
