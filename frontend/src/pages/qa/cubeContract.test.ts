import { describe, it, expect } from 'vitest'
import {
  cubeCreatePayload, cubeBreakPayload, cubeLoads, strengthMpa, hasOutlier, num,
  acceptanceGrades, acceptanceBadge, sigmaNote,
  parseWeight, densityGcc, breakFormProblems, registerLines, registerOrder, ageDays,
  registerSampleCode, registerEntryForm, registerEntryPayload, registerEntryProblems,
  type CubeForm, type BreakForm, type CubeRow, type GradeAcceptance,
} from './cubeContract'

const form: CubeForm = {
  castDate: '2026-09-24', structure: ' Wet Well Raft Bay-2 ', location: ' Habak IPS, Ch 0+150 ',
  grade: 'M30', mixType: 'design', cementBrand: 'UltraTech', cementType: 'OPC_43',
  waterCementRatio: '0.45', slumpMm: '100', curingCondition: 'lab_tank',
  cubeCount: 6, sampleNo: ' CUB-2026-042 ', supplierBatch: ' RMC-104 ', castBy: ' A. Wani ',
}

describe('cubeCreatePayload', () => {
  it('sends the field names the server actually accepts', () => {
    const p = cubeCreatePayload(form, 'proj-1')
    expect(p.sampleCode).toBe('CUB-2026-042')
    expect(p.pourLocation).toBe('Habak IPS, Ch 0+150')
    expect(p.structureElement).toBe('Wet Well Raft Bay-2')
    expect(p.batchOrMixId).toBe('RMC-104')
    expect(p.technicianName).toBe('A. Wani')
    expect(p.projectId).toBe('proj-1')
  })

  it('never sends a target strength', () => {
    // The server derives fck from the grade. A client-supplied value is how a
    // cube gets judged against the wrong one.
    expect(cubeCreatePayload(form, 'p')).not.toHaveProperty('fckRequiredMpa')
    expect(cubeCreatePayload(form, 'p')).not.toHaveProperty('targetStrengthMpa')
  })

  it('translates the curing option into the stored wording', () => {
    expect(cubeCreatePayload(form, 'p').curingMethod).toBe('Water Curing')
    expect(cubeCreatePayload({ ...form, curingCondition: 'site_cured' }, 'p').curingMethod)
      .toBe('Site Curing')
  })

  it('passes an unmapped curing option through rather than dropping it', () => {
    expect(cubeCreatePayload({ ...form, curingCondition: 'Autoclave' }, 'p').curingMethod)
      .toBe('Autoclave')
  })

  it('sends numbers for the numeric fields, not the form strings', () => {
    const p = cubeCreatePayload(form, 'p')
    expect(p.waterCementRatio).toBe(0.45)
    expect(p.slumpMm).toBe(100)
    expect(p.cubeCount).toBe(6)
  })

  it('omits a blank optional rather than sending zero', () => {
    // slump 0 is a real reading (a no-slump mix). Blank means unrecorded, and
    // storing it as 0 would be a measurement nobody took.
    const p = cubeCreatePayload({ ...form, slumpMm: '', waterCementRatio: '', supplierBatch: '  ' }, 'p')
    expect(p.slumpMm).toBeUndefined()
    expect(p.waterCementRatio).toBeUndefined()
    expect(p.batchOrMixId).toBeUndefined()
  })

  it('keeps a genuine zero slump', () => {
    expect(cubeCreatePayload({ ...form, slumpMm: '0' }, 'p').slumpMm).toBe(0)
  })

  it('defaults the cube count to the IS 456 minimum when blank', () => {
    expect(cubeCreatePayload({ ...form, cubeCount: '' }, 'p').cubeCount).toBe(6)
  })
})

describe('cubeBreakPayload', () => {
  const breakForm: BreakForm = {
    loadsKn: ['450', '462', '455'], breakDate: '2026-10-01',
    technician: ' S. Khan ', notes: ' Conical failure ',
  }

  it('uses loads7dKn at 7 days and loads28dKn at 28', () => {
    expect(cubeBreakPayload('7d', breakForm)).toMatchObject({ loads7dKn: [450, 462, 455] })
    expect(cubeBreakPayload('28d', breakForm)).toMatchObject({ loads28dKn: [450, 462, 455] })
  })

  it('does not send the other age key', () => {
    expect(cubeBreakPayload('7d', breakForm)).not.toHaveProperty('loads28dKn')
    expect(cubeBreakPayload('28d', breakForm)).not.toHaveProperty('loads7dKn')
  })

  it('carries the break date and technician the form collects', () => {
    const p = cubeBreakPayload('7d', breakForm)
    expect(p.breakDate).toBe('2026-10-01')
    expect(p.technicianName).toBe('S. Khan')
    expect(p.remarks).toBe('Conical failure')
  })

  it('drops blank, zero and non-numeric loads', () => {
    const p = cubeBreakPayload('7d', { ...breakForm, loadsKn: ['450', '', '0', 'abc'] })
    expect(p.loads7dKn).toEqual([450])
  })

  it('sends an empty list when nothing was entered, so the server can refuse it', () => {
    const p = cubeBreakPayload('28d', { ...breakForm, loadsKn: ['', '', ''] })
    expect(p.loads28dKn).toEqual([])
  })
})

describe('cubeLoads', () => {
  const row = {
    load7d1Kn: '450.00', load7d2Kn: '462.00', load7d3Kn: null,
    load28d1Kn: 600, load28d2Kn: null, load28d3Kn: null,
  } as unknown as CubeRow

  it('reassembles the three columns into a list', () => {
    expect(cubeLoads(row, '7d')).toEqual([450, 462])
    expect(cubeLoads(row, '28d')).toEqual([600])
  })

  it('returns empty for a cube not yet broken', () => {
    expect(cubeLoads({} as CubeRow, '7d')).toEqual([])
  })
})

describe('strengthMpa', () => {
  it('divides the load by the 150mm cube area', () => {
    // 450 kN over 22,500 mm² = 20 MPa.
    expect(strengthMpa(450)).toBe(20)
    expect(strengthMpa(562.5)).toBe(25)
  })
})

describe('hasOutlier', () => {
  it('flags a specimen more than 15% off the set average', () => {
    expect(hasOutlier([20, 20, 30])).toBe(true)
  })

  it('accepts a set within 15%', () => {
    expect(hasOutlier([20, 21, 22])).toBe(false)
  })

  it('does not judge an incomplete set', () => {
    // IS 456 Annex B is about a set of three. Two readings are a part-entered
    // form, not a failing sample.
    expect(hasOutlier([20, 30])).toBe(false)
    expect(hasOutlier([])).toBe(false)
  })

  it('does not divide by a zero mean', () => {
    expect(hasOutlier([0, 0, 0])).toBe(false)
  })

  it('is exclusive at exactly 15%', () => {
    // 17.0 / 20.0 / 23.0 has a mean of 20 and outliers at exactly 15%, which
    // IS 456 accepts.
    expect(hasOutlier([17, 20, 23])).toBe(false)
  })
})

describe('num', () => {
  it('reads a decimal column that arrived as a string', () => {
    expect(num('25.50')).toBe(25.5)
  })

  it('distinguishes not-recorded from zero', () => {
    expect(num(null)).toBeNull()
    expect(num(undefined)).toBeNull()
    expect(num('')).toBeNull()
    expect(num(0)).toBe(0)
    expect(num('0')).toBe(0)
  })

  it('returns null rather than NaN for junk', () => {
    expect(num('n/a')).toBeNull()
  })
})

describe('IS 456 acceptance on the register', () => {
  const grade: GradeAcceptance = {
    grade: 'M25', fck: 25, sigma: 4, sigmaSource: 'assumed', results: 7,
    groupMinMean: 28.5, individualMin: 22,
    groups: [{ number: 1, sampleIds: ['a', 'b', 'c', 'd'], mean: 29.4, complete: true, complies: true }],
    belowIndividual: 0, invalid: 0, incomplete: 0, verdict: 'complies',
  }

  it('reads the grades off the list response, and none off an older server', () => {
    expect(acceptanceGrades({ items: [], acceptance: { grades: [grade] } })).toEqual([grade])
    expect(acceptanceGrades({ items: [], stats: {} })).toEqual([])
    expect(acceptanceGrades(null)).toEqual([])
  })

  it('names each verdict in words, never pass or fail on its own', () => {
    const base = { result: 27, group: 2, groupFilled: 3, groupMean: 27.9 }
    expect(acceptanceBadge({ ...base, status: 'pending' })).toEqual({ label: 'Group 2: 3 of 4', tone: 'info' })
    expect(acceptanceBadge({ ...base, status: 'group_fails' })).toEqual({ label: 'Group 2 fails', tone: 'bad' })
    expect(acceptanceBadge({ ...base, status: 'below_individual' }, 22)).toEqual({ label: 'Below 22 MPa', tone: 'bad' })
    expect(acceptanceBadge({ ...base, status: 'complies' }).tone).toBe('good')
    expect(acceptanceBadge({ ...base, status: 'invalid' }).label).toBe('Invalid sample')
  })

  it('says where σ came from', () => {
    expect(sigmaNote(grade)).toBe('σ 4.0 assumed (Table 8) until 30 results; 7 so far')
    expect(sigmaNote({ ...grade, sigmaSource: 'established', sigma: 2.034, results: 31 })).toBe('σ 2.03 from 31 results')
  })
})

// ── The handwritten register's columns ──────────────────────────────────────

// S.No 24 of the site's book: Blower Room P-01, P-02, M30, cast 15 Sep 2026.
const sno24 = {
  id: 's24', grade: 'M30', castDate: '2026-09-15', fckRequiredMpa: '30.00', stage: 'PASSED', atRisk: false,
  registerNo: 24, sampleCode: 'REG-024', pourLocation: 'Blower Room P-01, P-02',
  test7dDate: '2026-09-22', break7dDate: '2026-09-22', test28dDate: '2026-10-13', break28dDate: '2026-10-13',
  load7d1Kn: '510.00', load7d2Kn: '530.00', load7d3Kn: '500.00',
  weight7d1G: '8240.0', weight7d2G: '8192.0', weight7d3G: '8224.0',
  load28d1Kn: '790.00', load28d2Kn: '810.00', load28d3Kn: '760.00',
  weight28d1G: null, weight28d2G: null, weight28d3G: null,
  signedKipl7d: true, signedUeed7d: false, signedKipl28d: true, signedUeed28d: false,
} as unknown as CubeRow

describe('register weights and density', () => {
  it('takes grams as the book writes them, or kg', () => {
    expect(parseWeight('8240')).toEqual({ grams: 8240 })
    expect(parseWeight('8.24')).toEqual({ grams: 8240 })
    expect(parseWeight('')).toEqual({ grams: null })
  })

  it('refuses a weight no 150 mm cube has', () => {
    expect(parseWeight('824').error).toMatch(/824 g/)
    expect(parseWeight('82400').error).toBeDefined()
    expect(parseWeight('abc').error).toBeDefined()
  })

  it('works density as weight over 3375 cm³, to three places', () => {
    expect([8240, 8192, 8224].map(densityGcc)).toEqual([2.441, 2.427, 2.437])
    expect(densityGcc(null)).toBeNull()
  })
})

describe('cubeBreakPayload with weights', () => {
  const base: BreakForm = { loadsKn: ['510', '530', '500'], weightsG: ['8240', '8.192', '8224'], breakDate: '2026-09-22', technician: '', notes: '' }

  it('sends each cube’s weight in grams beside its load', () => {
    expect(cubeBreakPayload('7d', base)).toMatchObject({ loads7dKn: [510, 530, 500], weights7dG: [8240, 8192, 8224] })
  })

  it('keeps a weight with its own cube when a blank load is dropped', () => {
    const p = cubeBreakPayload('28d', { ...base, loadsKn: ['790', '', '760'], weightsG: ['8321', '', '8271'] })
    expect(p).toMatchObject({ loads28dKn: [790, 760], weights28dG: [8321, 8271] })
  })

  it('sends no weights when none were entered, and the signatures when given', () => {
    const p = cubeBreakPayload('7d', { ...base, weightsG: ['', '', ''], signedKipl: true, signedUeed: false })
    expect(p).not.toHaveProperty('weights7dG')
    expect(p).toMatchObject({ signedKipl: true, signedUeed: false })
  })

  it('names a weight without a load, and a weight that is not one', () => {
    expect(breakFormProblems({ ...base, loadsKn: ['510', '', '500'] })).toEqual(['Cube 2 has a weight but no crushing load'])
    expect(breakFormProblems({ ...base, weightsG: ['824', '', ''] })[0]).toMatch(/^Cube 1: 824 g/)
    expect(breakFormProblems(base)).toEqual([])
  })
})

describe('register lines and order', () => {
  it('works out the book’s lines when an older server does not send them', () => {
    const l = registerLines(sno24, '7d')
    expect(l.map(x => x.densityGcc)).toEqual([2.441, 2.427, 2.437])
    expect(l.map(x => x.strengthNmm2)).toEqual([22.67, 23.56, 22.22])
    expect(registerLines(sno24, '28d')[1]).toEqual({ n: 2, weightG: null, densityGcc: null, loadKn: 810, strengthNmm2: 36 })
  })

  it('prefers the lines the server sends', () => {
    const sent = [1, 2, 3].map(n => ({ n, weightG: 1, densityGcc: 1, loadKn: 1, strengthNmm2: 1 }))
    expect(registerLines({ ...sno24, register: { cubes7d: sent, cubes28d: sent } }, '7d')).toBe(sent)
  })

  it('reads as the book does: by S.No, then the unnumbered sets by cast date', () => {
    const rows = [
      { ...sno24, id: 'a', registerNo: null, castDate: '2026-12-02' },
      { ...sno24, id: 'b', registerNo: 25 },
      { ...sno24, id: 'c', registerNo: null, castDate: '2026-12-01' },
      { ...sno24, id: 'd', registerNo: 24 },
    ] as CubeRow[]
    expect(registerOrder(rows).map(r => r.id)).toEqual(['d', 'b', 'c', 'a'])
  })

  it('counts the age in days from casting', () => {
    expect(ageDays('2026-09-15', '2026-09-22')).toBe(7)
    expect(ageDays('2026-09-15', '2026-10-13T00:00:00Z')).toBe(28)
    expect(ageDays('2026-09-15', null)).toBeNull()
  })
})

describe('register S.No on a new set', () => {
  it('sends the S.No, and makes the sample code from it when none is typed', () => {
    const p = cubeCreatePayload({ ...form, sampleNo: ' ', registerNo: '28' }, 'p')
    expect(p.registerNo).toBe(28)
    expect(p.sampleCode).toBe('REG-028')
    expect(cubeCreatePayload({ ...form, registerNo: '' }, 'p').registerNo).toBeUndefined()
    expect(registerSampleCode(7)).toBe('REG-007')
  })
})

describe('register entry', () => {
  it('fills the dialog from the set as stored', () => {
    const f = registerEntryForm(sno24)
    expect(f.registerNo).toBe('24')
    expect(f.weights7dG).toEqual(['8240', '8192', '8224'])
    expect(f.weights28dG).toEqual(['', '', ''])
    expect(f.signedUeed28d).toBe(false)
  })

  it('back-fills the 28-day weights and UEED’s signature without touching a strength', () => {
    const f = { ...registerEntryForm(sno24), weights28dG: ['8321', '8290', '8.271'], signedUeed28d: true }
    expect(registerEntryProblems(sno24, f)).toEqual([])
    expect(registerEntryPayload(sno24, f)).toEqual({
      registerNo: 24,
      weights7dG: [8240, 8192, 8224], signedKipl7d: true, signedUeed7d: false,
      weights28dG: [8321, 8290, 8271], signedKipl28d: true, signedUeed28d: true,
    })
  })

  it('sends nothing for an age not yet crushed, and clears an S.No left blank', () => {
    const fresh = { ...sno24, break28dDate: null, load28d1Kn: null, load28d2Kn: null, load28d3Kn: null } as CubeRow
    const p = registerEntryPayload(fresh, { ...registerEntryForm(fresh), registerNo: '' })
    expect(p.registerNo).toBeNull()
    expect(p).not.toHaveProperty('weights28dG')
    expect(p).not.toHaveProperty('signedUeed28d')
  })

  it('refuses a bad S.No and a weight against a cube never crushed', () => {
    const oneShort = { ...sno24, load28d3Kn: null } as CubeRow
    const f = { ...registerEntryForm(oneShort), registerNo: '2.5', weights28dG: ['8321', '8290', '8271'] }
    expect(registerEntryProblems(oneShort, f)).toEqual(['S.No must be a whole number, not "2.5"', '28-day cube 3 has not been crushed'])
  })
})
