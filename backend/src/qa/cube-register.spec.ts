import { breakLine, crushedCubes, densityGcc, registerCubes, requestFlag, strengthNmm2, weightGrams } from './cube-register'

describe('cube register columns', () => {
  // S.No 24 of the site register: Blower Room P-01, P-02, cast 15.09.26, M-30
  it('reproduces the handwritten 7-day line', () => {
    const cubes = registerCubes([510, 530, 500], [8240, 8192, 8224])
    expect(cubes.map(c => c.densityGcc)).toEqual([2.441, 2.427, 2.437])
    expect(cubes.map(c => c.strengthNmm2)).toEqual([22.67, 23.56, 22.22])
  })

  it('reproduces the handwritten 28-day line', () => {
    const cubes = registerCubes(['790.00', '810.00', '760.00'], ['8321.0', '8290.0', '8271.0'])
    expect(cubes.map(c => c.densityGcc)).toEqual([2.465, 2.456, 2.451])
    expect(cubes.map(c => c.strengthNmm2)).toEqual([35.11, 36, 33.78])
  })

  it('reads a weight in grams or kilograms', () => {
    expect(weightGrams(8240)).toBe(8240)
    expect(weightGrams('8.24')).toBe(8240)
    expect(weightGrams('')).toBeNull()
    expect(weightGrams(null)).toBeNull()
  })

  it('refuses a weight no 150 mm cube could have', () => {
    expect(() => weightGrams(82400)).toThrow(/not the weight of a 150 mm cube/)
    expect(() => weightGrams(824)).toThrow(/not the weight/)
    expect(() => weightGrams('abc')).toThrow(/not a weight/)
    expect(() => weightGrams(-1)).toThrow(/not a weight/)
  })

  it('keeps each weight with its own cube when a load is left blank', () => {
    expect(crushedCubes([510, '', 500], [8240, '', 8224])).toEqual([
      { loadKn: 510, weightG: 8240 },
      { loadKn: 500, weightG: 8224 },
    ])
  })

  it('refuses a weight for a cube that was not crushed', () => {
    expect(() => crushedCubes([510, ''], [8240, 8192])).toThrow(/Cube 2 has a weight but no crushing load/)
  })

  it('allows loads without weights', () => {
    expect(crushedCubes([510, 530, 500])).toEqual([
      { loadKn: 510, weightG: null }, { loadKn: 530, weightG: null }, { loadKn: 500, weightG: null },
    ])
  })

  it('has nothing to show for a cube not yet crushed', () => {
    expect(densityGcc(null)).toBeNull()
    expect(strengthNmm2(0)).toBeNull()
    expect(registerCubes([], [])[2]).toEqual({ n: 3, weightG: null, densityGcc: null, loadKn: null, strengthNmm2: null })
  })
})

describe('a yes or no from a request', () => {
  it('reads true and false, also as text and 1/0, and nothing else', () => {
    expect([true, 'true', 1, '1'].map(requestFlag)).toEqual([true, true, true, true])
    expect([false, 'false', 0, '0'].map(requestFlag)).toEqual([false, false, false, false])
    expect([undefined, null].map(requestFlag)).toEqual([undefined, undefined])
    for (const v of ['yes', '', 'False', 2, {}]) expect(() => requestFlag(v)).toThrow('must be true or false')
  })
})

describe('a break line, first entered or corrected', () => {
  const recorded = { loadsKn: [510, 530, 500], weightsG: [8240, 8192, 8224], date: '2026-09-22' }
  const crushed = (loads: number[], weights: (number | null)[] = []) => loads.map((loadKn, i) => ({ loadKn, weightG: weights[i] ?? null }))

  it('is never a change the first time', () => {
    const { line, changed } = breakLine({ loadsKn: [null, null, null], weightsG: [null, null, null], date: null }, crushed([510, 530]), false, '2026-09-22')
    expect(changed).toBe(false)
    expect(line).toEqual({ loadsKn: [510, 530, null], weightsG: [null, null, null], date: '2026-09-22' })
  })

  it('keeps the recorded weights when a correction does not send them', () => {
    const { line, changed } = breakLine(recorded, crushed([510, 520, 500]), false, '2026-09-22')
    expect(line.weightsG).toEqual([8240, 8192, 8224])
    expect(changed).toBe(true)
  })

  it('cannot match old weights to cubes once the count changes, so takes what was sent', () => {
    expect(breakLine(recorded, crushed([510, 500]), false, '2026-09-22').line.weightsG).toEqual([null, null, null])
  })

  it('is no change when the same numbers come back, whatever their type', () => {
    expect(breakLine(recorded, crushed([510, 530, 500], [8240, 8192, 8224]), true, '2026-09-22').changed).toBe(false)
    expect(breakLine(recorded, crushed([510, 530, 500]), false, '2026-09-22').changed).toBe(false)
    // Finer than the columns keep (loads 0.01 kN, weights 0.1 g) is the same number.
    expect(breakLine(recorded, crushed([510.001, 530, 500], [8240.02, 8192, 8224]), true, '2026-09-22').changed).toBe(false)
  })

  it('is a change when a weight or the day changes', () => {
    expect(breakLine(recorded, crushed([510, 530, 500], [8240, 8190, 8224]), true, '2026-09-22').changed).toBe(true)
    expect(breakLine(recorded, crushed([510, 530, 500]), false, '2026-09-23').changed).toBe(true)
  })
})
