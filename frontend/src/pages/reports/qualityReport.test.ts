import { describe, it, expect } from 'vitest'
import { buildQualityReport, monthBounds } from './qualityReport'
import type { CubeRow, GradeAcceptance, LabMachine } from '../qa/cubeContract'

// S.No 24–27 of the site's book: Blower Room piles, M30, crushed at 28 days on 13–21 Oct 2026.
const set = (sno: number, cast: string, b7: string, b28: string, l28: number[], avg28: number): CubeRow => ({
  id: `s${sno}`, registerNo: sno, sampleCode: `REG-0${sno}`, grade: 'M30', fckRequiredMpa: '30.00', castDate: cast,
  pourLocation: `Blower Room set ${sno}`, structureElement: 'Pile', stage: 'PASSED', atRisk: false,
  test7dDate: b7, break7dDate: b7, test28dDate: b28, break28dDate: b28,
  load7d1Kn: '510', load7d2Kn: '530', load7d3Kn: '500', avgStrength7dMpa: '22.82',
  load28d1Kn: String(l28[0]), load28d2Kn: String(l28[1]), load28d3Kn: String(l28[2]), avgStrength28dMpa: String(avg28),
  weight28d1G: '8321', weight28d2G: '8290', weight28d3G: '8271',
  signedKipl7d: true, signedUeed7d: false, signedKipl28d: true, signedUeed28d: false,
  acceptance: { status: 'complies', result: avg28, group: 1, groupFilled: 4, groupMean: 35.03 },
  ctm: { break7d: { status: 'none', calibration: null }, break28d: { status: 'none', calibration: null } },
})

const rows = [
  set(25, '2026-09-16', '2026-09-23', '2026-10-14', [810, 760, 800], 35.11),
  set(24, '2026-09-15', '2026-09-22', '2026-10-13', [790, 810, 760], 34.96),
  set(26, '2026-09-22', '2026-09-29', '2026-10-20', [780, 820, 750], 34.81),
  set(27, '2026-09-23', '2026-09-30', '2026-10-21', [800, 820, 760], 35.26),
]
const m30: GradeAcceptance = {
  grade: 'M30', fck: 30, sigma: 5, sigmaSource: 'assumed', results: 4, groupMinMean: 34, individualMin: 27,
  groups: [{ number: 1, sampleIds: ['s24', 's25', 's26', 's27'], mean: 35.03, complete: true, complies: true }],
  belowIndividual: 0, invalid: 0, incomplete: 0, verdict: 'complies',
}

const base = { today: '2026-12-16', rows, grades: [m30], machines: [] as LabMachine[], ncrs: [], inspections: [], projectGrades: ['M25', 'M30'] }

describe('monthBounds', () => {
  it('ends a running month today', () => {
    expect(monthBounds('2026-12', '2026-12-16')).toEqual({ from: '2026-12-01', to: '2026-12-16', inProgress: true })
    expect(monthBounds('2026-10', '2026-12-16')).toEqual({ from: '2026-10-01', to: '2026-10-31', inProgress: false })
    expect(monthBounds('2028-02', '2028-12-01').to).toBe('2028-02-29')
    expect(monthBounds('2026-02', '9999-12-31').to).toBe('2026-02-28')
    expect(monthBounds('2026-11', '9999-12-31').to).toBe('2026-11-30')
  })
})

describe('buildQualityReport', () => {
  it('lists the month’s breaks in date order with the book’s figures', () => {
    const r = buildQualityReport({ ...base, month: '2026-10' })
    expect(r.breaks.map(b => b.registerNo)).toEqual([24, 25, 26, 27])
    expect(r.breaks.every(b => b.age === '28d' && b.ageDays === 28)).toBe(true)
    expect(r.breaks[0].cubes.map(c => c.strengthNmm2)).toEqual([35.11, 36, 33.78])
    expect(r.breaks[0].cubes[0].densityGcc).toBe(2.465)
    expect(r.breaks[0].verdict).toBe('Complies (IS 456)')
    expect(r.grades.map(g => [g.grade, g.results28d, g.mean28d, g.min28d])).toEqual([['M25', 0, null, null], ['M30', 4, 35.03, 34.81]])
    expect(r.cast).toHaveLength(0)
  })

  it('says UEED has not countersigned, and that no CTM calibration covers the breaks', () => {
    const r = buildQualityReport({ ...base, month: '2026-10' })
    expect(r.signatures).toEqual({ lines: 4, kipl: 4, ueed: 0 })
    expect(r.ctm.uncovered).toBe(4)
    const text = r.findings.map(f => f.text).join(' | ')
    expect(text).toContain('UEED has not countersigned 4 of the 4 test lines')
    expect(text).toContain('4 breaks were on a CTM not in recorded calibration')
    expect(text).toContain('not in the lab register')
  })

  it('puts the casting month’s sets and their 7-day breaks in September', () => {
    const r = buildQualityReport({ ...base, month: '2026-09' })
    expect(r.cast.map(c => c.registerNo)).toEqual([24, 25, 26, 27])
    expect(r.breaks.map(b => `${b.registerNo}-${b.age}`)).toEqual(['24-7d', '25-7d', '26-7d', '27-7d'])
  })

  it('counts the month’s NCRs and inspections, and what is still open', () => {
    const r = buildQualityReport({
      ...base, month: '2026-10',
      ncrs: [
        { id: 'n1', ncrNo: 'NCR-1', date: '2026-10-05', workItem: 'Pile concrete', severity: 'major', status: 'open' },
        { id: 'n2', ncrNo: 'NCR-0', date: '2026-09-02', workItem: 'Shuttering', severity: 'minor', status: 'closed', closedDate: '2026-10-02' },
      ],
      inspections: [
        { id: 'i1', date: '2026-10-03', workItem: 'Concrete pour', overallResult: 'passed' },
        { id: 'i2', date: '2026-10-09', workItem: 'Reinforcement', overallResult: 'failed' },
        { id: 'i3', date: '2026-11-01', workItem: 'Concrete pour', overallResult: 'passed' },
      ],
    })
    expect(r.ncrs.raised.map(n => n.ncrNo)).toEqual(['NCR-1'])
    expect(r.ncrs.closed.map(n => n.ncrNo)).toEqual(['NCR-0'])
    expect(r.ncrs.open.map(n => n.ncrNo)).toEqual(['NCR-1'])
    expect(r.inspections).toMatchObject({ passed: 1, failed: 1, other: 0 })
    expect(r.findings.map(f => f.text).join(' ')).toContain('1 major or critical NCR still open')
  })

  it('lists breaks still owed, overdue first', () => {
    const fresh = { ...rows[0], id: 'n28', registerNo: 28, castDate: '2026-12-01', test7dDate: '2026-12-08', break7dDate: null, test28dDate: '2026-12-29', break28dDate: null, avgStrength7dMpa: null, avgStrength28dMpa: null } as CubeRow
    const r = buildQualityReport({ ...base, rows: [...rows, fresh], month: '2026-12' })
    expect(r.due).toHaveLength(1)
    expect(r.due[0]).toMatchObject({ age: '7d', date: '2026-12-08', overdue: true })
    // October, as it stood on 31 Oct: S.No 28 was not cast yet, and nothing else was owed.
    expect(buildQualityReport({ ...base, rows: [...rows, fresh], month: '2026-10' }).due).toEqual([])
    // September: the 28-day breaks of S.No 24–27 fell in October, so they were owed on 30 Sep.
    expect(buildQualityReport({ ...base, month: '2026-09' }).due.map(d => `${d.row.registerNo}-${d.age}`)).toEqual(['24-28d', '25-28d', '26-28d', '27-28d'])
  })
})
