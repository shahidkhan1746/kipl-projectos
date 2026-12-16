import { crushedCubes, densityGcc, registerCubes, strengthNmm2, weightGrams } from './cube-register'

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
