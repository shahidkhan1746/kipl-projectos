/**
 * The compression testing machine (CTM) the cubes are crushed on, and
 * whether it was in calibration on the day each cube was crushed.
 *
 * A strength read off a machine out of calibration is not a result anyone
 * has to accept: IS 516 has the machine verified, and UEED can set aside
 * every cube crushed on it in that time. So each break is checked against
 * the calibrations recorded for the site CTM:
 *
 *   valid         a calibration covers the day (calibrated on or before it,
 *                 valid until on or after it)
 *   before_first  crushed before the machine's first recorded calibration
 *   expired       crushed after a calibration ran out and before the next
 *   none          no calibration is recorded at all
 *
 * A calibration certificate is normally good for a year; when the form
 * leaves "valid until" blank, that is what is assumed.
 */

export interface Calibration {
  id: string
  /** YYYY-MM-DD */
  calibratedOn: string
  /** YYYY-MM-DD, inclusive. */
  validUntil: string
  agency?: string | null
  certificateNo?: string | null
  certificateUrl?: string | null
  remarks?: string | null
}

export type CalibrationStatus = 'valid' | 'expired' | 'before_first' | 'none'

export interface CalibrationCheck {
  status: CalibrationStatus
  /** The calibration covering the day, or the last one before it. */
  calibration: Calibration | null
}

/** Warn this many days before the calibration runs out. */
export const CALIBRATION_WARN_DAYS = 30

const day = (iso: string | Date) => (iso instanceof Date ? isoOf(iso) : String(iso).slice(0, 10))

function isoOf(d: Date): string {
  const p = (n: number) => String(n).padStart(2, '0')
  return `${d.getFullYear()}-${p(d.getMonth() + 1)}-${p(d.getDate())}`
}

/** A year less a day after the calibration: 15 Oct 2026 → 14 Oct 2027. */
export function defaultValidUntil(calibratedOn: string): string {
  const [y, m, d] = calibratedOn.slice(0, 10).split('-').map(Number)
  const next = new Date(Date.UTC(y + 1, m - 1, d))
  next.setUTCDate(next.getUTCDate() - 1)
  return next.toISOString().slice(0, 10)
}

/** Whole days from a to b (b − a), on the calendar. */
export function daysBetween(a: string, b: string): number {
  return Math.round((Date.parse(day(b)) - Date.parse(day(a))) / 86_400_000)
}

/** Was the machine in calibration on this day? */
export function calibrationOn(calibrations: Calibration[], date: string | Date | null | undefined): CalibrationCheck {
  if (!calibrations.length) return { status: 'none', calibration: null }
  if (!date) return { status: 'none', calibration: null }
  const d = day(date)
  const sorted = [...calibrations].sort((a, b) => a.calibratedOn.localeCompare(b.calibratedOn))
  const covering = sorted.filter(c => c.calibratedOn <= d && d <= c.validUntil)
  if (covering.length) return { status: 'valid', calibration: covering[covering.length - 1] }
  const before = sorted.filter(c => c.calibratedOn <= d)
  if (!before.length) return { status: 'before_first', calibration: sorted[0] }
  return { status: 'expired', calibration: before[before.length - 1] }
}

export interface CalibrationNow extends CalibrationCheck {
  /** Days until the current calibration runs out (0 on its last day); negative once it has. Null with none recorded. */
  daysLeft: number | null
  /** due: runs out within CALIBRATION_WARN_DAYS. */
  level: 'ok' | 'due' | 'expired' | 'none'
}

/** The machine's calibration as of today, for the dial. */
export function calibrationNow(calibrations: Calibration[], today: string): CalibrationNow {
  const check = calibrationOn(calibrations, today)
  if (check.status === 'none') return { ...check, daysLeft: null, level: 'none' }
  if (check.status === 'valid') {
    // The furthest-reaching calibration covering today, not merely the latest dated.
    const until = calibrations.filter(c => c.calibratedOn <= today && today <= c.validUntil)
      .reduce((m, c) => (c.validUntil > m ? c.validUntil : m), check.calibration!.validUntil)
    const daysLeft = daysBetween(today, until)
    return { ...check, daysLeft, level: daysLeft <= CALIBRATION_WARN_DAYS ? 'due' : 'ok' }
  }
  const last = check.calibration
  return { ...check, daysLeft: last && check.status === 'expired' ? daysBetween(today, last.validUntil) : null, level: 'expired' }
}

/** How a break's check reads in the register and the report. */
export function calibrationText(check: CalibrationCheck): string {
  switch (check.status) {
    case 'valid': return `CTM in calibration (to ${check.calibration!.validUntil})`
    case 'expired': return `CTM calibration had run out on ${check.calibration!.validUntil}`
    case 'before_first': return `Before the CTM's first recorded calibration (${check.calibration!.calibratedOn})`
    case 'none': return 'No CTM calibration recorded'
  }
}
