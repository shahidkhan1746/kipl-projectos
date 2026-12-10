/**
 * Rows typed or pasted from the contractor's signed daily sheets: checked as a
 * batch before anything is saved, so a bad paste changes nothing and says which
 * row to fix.
 */

export interface MeasurementRow {
  label: string
  installedOn?: string | null
  shift?: string | null
  depthEglM?: number | null
  lengthM?: number | null
  stoneBuckets?: number | null
  stoneM3?: number | null
  sheetRef?: string | null
}

export interface ExistingColumn {
  id: string
  label: string
  installedOn: string | null
  dateSource: string | null
  dateNote: string | null
  shift: 'day' | 'night' | null
  depthEglM: number | null
  lengthM: number | null
  stoneBuckets: number | null
  stoneM3: number | null
  sheetRef: string | null
}

export interface MeasurementChange {
  id: string
  label: string
  installedOn: string | null
  shift: 'day' | 'night' | null
  depthEglM: number | null
  lengthM: number | null
  stoneBuckets: number | null
  stoneM3: number | null
  sheetRef: string | null
  dateSource: string | null
  dateNote: string | null
}

export interface MeasurementError { row: number; label: string; message: string }

export interface Window { from: string | null; to: string | null }

const LIMITS = {
  lengthM: [0.5, 30],
  depthEglM: [0.5, 40],
  stoneBuckets: [0.1, 50],
  stoneM3: [0.1, 100],
} as const

const NAMES: Record<keyof typeof LIMITS, string> = {
  lengthM: 'Length below cut-off',
  depthEglM: 'Depth from ground level',
  stoneBuckets: 'Stone buckets',
  stoneM3: 'Stone',
}

const ISO = /^\d{4}-\d{2}-\d{2}$/

/** A real calendar date in YYYY-MM-DD: 2026-02-30 is not one. */
export function validDate(s: string) {
  if (!ISO.test(s)) return false
  const d = new Date(`${s}T00:00:00Z`)
  return !Number.isNaN(d.getTime()) && d.toISOString().slice(0, 10) === s
}

/** Labels are matched loosely: "897", " 897 ", "t1" and "T1" all find their column. */
export const normaliseLabel = (s: string) => String(s ?? '').trim().toUpperCase().replace(/^0+(?=\d)/, '')

export function checkMeasurements(rows: MeasurementRow[], existing: ExistingColumn[], window: Window, today: string) {
  const byLabel = new Map(existing.map(c => [normaliseLabel(c.label), c]))
  const seen = new Map<string, number>()
  const errors: MeasurementError[] = []
  const changes: MeasurementChange[] = []

  rows.forEach((row, i) => {
    const n = i + 1
    const label = normaliseLabel(row.label)
    const fail = (message: string) => errors.push({ row: n, label: label || '(blank)', message })
    if (!label) return fail('No column number.')
    const col = byLabel.get(label)
    if (!col) return fail(`There is no column ${label} in this work.`)
    if (seen.has(label)) return fail(`Column ${label} is also on row ${seen.get(label)}.`)
    seen.set(label, n)

    // What a row leaves blank keeps its value: a second paste of lengths alone doesn't wipe the stone.
    const values: Record<keyof typeof LIMITS, number | null> = {
      lengthM: col.lengthM, depthEglM: col.depthEglM, stoneBuckets: col.stoneBuckets, stoneM3: col.stoneM3,
    }
    const blank = (v: unknown) => v == null || String(v).trim() === ''
    let given = 0
    let bad = false
    for (const key of Object.keys(LIMITS) as (keyof typeof LIMITS)[]) {
      const v = row[key]
      if (blank(v)) continue
      given++
      const x = Number(v)
      const [lo, hi] = LIMITS[key]
      if (!Number.isFinite(x) || x < lo || x > hi) { fail(`${NAMES[key]} must be between ${lo} and ${hi}.`); bad = true; continue }
      values[key] = Math.round(x * 1000) / 1000
    }
    if (bad) return
    if (values.lengthM != null && values.depthEglM != null && values.depthEglM < values.lengthM) {
      return fail('Depth from ground level is less than the length below cut-off; they look swapped.')
    }

    let shift = col.shift
    if (!blank(row.shift)) {
      given++
      const s = String(row.shift).trim().toLowerCase()
      if (s !== 'day' && s !== 'night') return fail('Shift must be day or night.')
      shift = s
    }
    if (!blank(row.sheetRef)) given++
    if (!blank(row.installedOn)) given++
    if (given === 0) return fail('Nothing on this row besides the column number.')

    let installedOn = col.installedOn
    let dateSource = col.dateSource
    let dateNote = col.dateNote
    const date = blank(row.installedOn) ? '' : String(row.installedOn).trim()
    if (date) {
      if (!validDate(date)) return fail(`"${date}" is not a date (use YYYY-MM-DD).`)
      if (date > today) return fail('The date is in the future.')
      if (window.from && date < window.from) return fail(`The date is before the work started (${window.from}).`)
      if (window.to && date > window.to) return fail(`The date is after the work was completed (${window.to}).`)
      if (date !== col.installedOn && col.installedOn) {
        // The signed sheet is the better record; the date it replaces stays on file.
        dateNote = [col.dateNote, `The WhatsApp report dated it ${col.installedOn}; the signed sheet says ${date}.`].filter(Boolean).join(' ')
      }
      installedOn = date
      dateSource = 'signed_sheet'
    }

    const sheetRef = blank(row.sheetRef) ? col.sheetRef : String(row.sheetRef).trim().slice(0, 80)
    changes.push({ id: col.id, label: col.label, installedOn, shift, ...values, sheetRef, dateSource, dateNote })
  })

  return { changes, errors }
}
