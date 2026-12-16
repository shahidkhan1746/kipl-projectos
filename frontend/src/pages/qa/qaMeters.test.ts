import { describe, it, expect } from 'vitest'
import { strengthMeter, calibrationMeter, signatureShare, uncalibratedBreaks, densityRange, siteCtm } from './qaMeters'
import type { CubeRow, GradeAcceptance, LabMachine } from './cubeContract'

describe('strength meter', () => {
  it('reads the latest IS 456 group against its two limits', () => {
    const m30: GradeAcceptance = {
      grade: 'M30', fck: 30, sigma: 5, sigmaSource: 'assumed', results: 4, groupMinMean: 34, individualMin: 27,
      groups: [{ number: 1, sampleIds: ['a', 'b', 'c', 'd'], mean: 35.03, complete: true, complies: true }],
      belowIndividual: 0, invalid: 0, incomplete: 0, verdict: 'complies',
    }
    expect(strengthMeter('M30', m30)).toMatchObject({ mean: 35.03, filled: 4, group: 1, level: 'good', min: 20, max: 45, groupMin: 34, individualMin: 27 })
    expect(strengthMeter('M30', { ...m30, groups: [{ ...m30.groups[0], mean: 31 }] }).level).toBe('watch')
    expect(strengthMeter('M30', { ...m30, groups: [{ ...m30.groups[0], mean: 26 }] }).level).toBe('low')
  })

  it('uses the Table 8 limits before a grade has a result', () => {
    expect(strengthMeter('M25', undefined)).toMatchObject({ fck: 25, groupMin: 28.5, individualMin: 22, mean: null, level: 'unknown' })
    expect(strengthMeter('M30', undefined).groupMin).toBe(34)
  })
})

describe('calibration meter', () => {
  const ctm = (now: LabMachine['now']): LabMachine => ({ id: 'c', kind: 'ctm', name: 'CTM', active: true, calibrations: [], now })
  it('reads days left, and says when there is nothing to read', () => {
    expect(calibrationMeter(null)).toMatchObject({ level: 'none', text: 'No CTM recorded' })
    expect(calibrationMeter(ctm({ status: 'none', calibration: null, daysLeft: null, level: 'none' })).text).toBe('No calibration recorded')
    const cal = { id: 'k', calibratedOn: '2026-10-15', validUntil: '2027-10-14' }
    expect(calibrationMeter(ctm({ status: 'valid', calibration: cal, daysLeft: 302, level: 'ok' }))).toMatchObject({ daysLeft: 302, text: 'Valid until 2027-10-14' })
    expect(calibrationMeter(ctm({ status: 'expired', calibration: cal, daysLeft: -6, level: 'expired' })).text).toBe('Ran out on 2027-10-14')
    expect(siteCtm([{ ...ctm({ status: 'none', calibration: null, daysLeft: null, level: 'none' }), active: false }])).toBeNull()
  })
})

describe('register shares', () => {
  const row = (over: Partial<CubeRow>): CubeRow => ({ id: 'x', grade: 'M30', castDate: '2026-09-15', fckRequiredMpa: 30, stage: 'PASSED', atRisk: false, ...over })
  const rows = [
    row({ break7dDate: '2026-09-22', avgStrength7dMpa: '22.82', signedUeed7d: false, signedKipl7d: true, break28dDate: '2026-10-13', avgStrength28dMpa: '34.96', signedUeed28d: true, signedKipl28d: true,
      ctm: { break7d: { status: 'before_first', calibration: null }, break28d: { status: 'valid', calibration: null } },
      register: { cubes7d: [{ n: 1, weightG: 8240, densityGcc: 2.441, loadKn: 510, strengthNmm2: 22.67 }], cubes28d: [{ n: 1, weightG: 8321, densityGcc: 2.465, loadKn: 790, strengthNmm2: 35.11 }] } }),
    row({ id: 'y' }),
  ]
  it('counts crushed lines and who signed them', () => {
    expect(signatureShare(rows)).toEqual({ lines: 2, ueed: 1, kipl: 2, ueedPct: 50 })
    expect(signatureShare([])).toMatchObject({ lines: 0, ueedPct: null })
  })
  it('counts breaks off calibration, and the density spread', () => {
    expect(uncalibratedBreaks(rows)).toBe(1)
    expect(densityRange(rows)).toEqual({ min: 2.441, max: 2.465, cubes: 2 })
    expect(densityRange([row({})])).toBeNull()
  })
})
