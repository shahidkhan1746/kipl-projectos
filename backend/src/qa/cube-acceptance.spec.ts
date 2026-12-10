import { assumedSigma, cubeAcceptance, IS456_ACCEPTANCE, type AcceptanceRow } from './cube-acceptance'

/** A set crushed at 28 days with these cube strengths (MPa). 22.5 kN per MPa on a 150 mm cube. */
function set(id: string, grade: string, castDate: string, mpa: number[], fck?: number): AcceptanceRow {
  const fckByGrade: Record<string, number> = { M15: 15, M20: 20, M25: 25, M30: 30, M35: 35, M40: 40, M50: 50 }
  const kn = mpa.map(m => +(m * 22.5).toFixed(2))
  return {
    id,
    sampleCode: id,
    grade,
    fckRequiredMpa: String((fck ?? fckByGrade[grade]).toFixed(2)),
    castDate,
    load28d1Kn: kn[0] ?? null,
    load28d2Kn: kn[1] ?? null,
    load28d3Kn: kn[2] ?? null,
  }
}

/** Three cubes all at one strength: a clean sample with that result. */
const at = (id: string, grade: string, day: number, mpa: number) =>
  set(id, grade, `2026-10-${String(day).padStart(2, '0')}`, [mpa, mpa, mpa])

describe('IS 456 acceptance thresholds', () => {
  it.each([
    // grade, Table 8 σ, group mean needed, individual minimum
    ['M15', 3.5, 18, 12],   // 0.825 × 3.5 = 2.89 → 3.0; fck + 3
    ['M20', 4.0, 23.5, 17], // 0.825 × 4.0 = 3.3 → 3.5 beats + 3
    ['M25', 4.0, 28.5, 22],
    ['M30', 5.0, 34, 27],   // 0.825 × 5.0 = 4.125 → 4.0
    ['M40', 5.0, 44, 37],
  ])('%s: σ %d assumed, groups of four average at least %d, no result under %d', (grade, sigma, groupMin, indivMin) => {
    const report = cubeAcceptance([at('a', grade as string, 1, 60)])
    const g = report.grades[0]
    expect(assumedSigma(grade as string)).toBe(sigma)
    expect(g.sigma).toBe(sigma)
    expect(g.sigmaSource).toBe('assumed')
    expect(g.groupMinMean).toBe(groupMin)
    expect(g.individualMin).toBe(indivMin)
  })
})

describe('cubeAcceptance', () => {
  it('fails a group whose sets each reached fck, which the register called passed', () => {
    const report = cubeAcceptance([
      at('s1', 'M25', 1, 25.4), at('s2', 'M25', 2, 26.0), at('s3', 'M25', 3, 27.2), at('s4', 'M25', 4, 28.0),
    ])
    const g = report.grades[0]
    expect(g.groups).toEqual([{ number: 1, sampleIds: ['s1', 's2', 's3', 's4'], mean: 26.65, complete: true, complies: false }])
    expect(g.verdict).toBe('fails')
    expect(report.bySample.s1.status).toBe('group_fails')
  })

  it('accepts a set under fck when its group meets the mean and it clears fck − 3', () => {
    const report = cubeAcceptance([
      at('s1', 'M25', 1, 23.0), at('s2', 'M25', 2, 30.0), at('s3', 'M25', 3, 31.0), at('s4', 'M25', 4, 31.0),
    ])
    expect(report.grades[0].groups[0].mean).toBe(28.75)
    expect(report.bySample.s1).toEqual({ status: 'complies', result: 23, group: 1, groupFilled: 4, groupMean: 28.75 })
    expect(report.grades[0].verdict).toBe('complies')
  })

  it('fails a single result below fck − 3 even when its group passes', () => {
    const report = cubeAcceptance([
      at('s1', 'M25', 1, 21.5), at('s2', 'M25', 2, 31.0), at('s3', 'M25', 3, 31.0), at('s4', 'M25', 4, 31.0),
    ])
    expect(report.grades[0].groups[0].complies).toBe(true)
    expect(report.bySample.s1.status).toBe('below_individual')
    expect(report.bySample.s2.status).toBe('complies')
    expect(report.grades[0].belowIndividual).toBe(1)
    expect(report.grades[0].verdict).toBe('fails')
  })

  it('holds judgement until a group has four results', () => {
    const report = cubeAcceptance([at('s1', 'M25', 1, 29), at('s2', 'M25', 2, 30), at('s3', 'M25', 3, 27)])
    expect(report.bySample.s3).toEqual({ status: 'pending', result: 27, group: 1, groupFilled: 3, groupMean: 28.67 })
    expect(report.grades[0].groups[0].complies).toBeNull()
    expect(report.grades[0].verdict).toBe('pending')
  })

  it('groups four at a time without overlap, in cast order', () => {
    const days = [9, 2, 5, 1, 7, 3, 8, 4, 6]
    const report = cubeAcceptance(days.map(d => at(`d${d}`, 'M25', d, 30)))
    const g = report.grades[0]
    expect(g.groups.map(x => x.sampleIds)).toEqual([
      ['d1', 'd2', 'd3', 'd4'], ['d5', 'd6', 'd7', 'd8'], ['d9'],
    ])
    expect(g.groups.map(x => x.complies)).toEqual([true, true, null])
    expect(report.bySample.d9.status).toBe('pending')
    expect(g.verdict).toBe('complies')
  })

  it('leaves out a sample with a cube more than 15% off its mean, without it taking a place', () => {
    const report = cubeAcceptance([
      set('bad', 'M25', '2026-10-01', [30, 30, 22]), // 22 is 18% under the mean of 27.3
      at('s2', 'M25', 2, 30), at('s3', 'M25', 3, 30), at('s4', 'M25', 4, 30), at('s5', 'M25', 5, 30),
    ])
    expect(report.bySample.bad).toEqual({ status: 'invalid', result: null, group: null, groupFilled: null, groupMean: null })
    expect(report.grades[0].groups[0].sampleIds).toEqual(['s2', 's3', 's4', 's5'])
    expect(report.grades[0].invalid).toBe(1)
  })

  it('does not count a set with fewer than three cubes crushed as a result', () => {
    const report = cubeAcceptance([set('two', 'M25', '2026-10-01', [30, 31]), at('s2', 'M25', 2, 30)])
    expect(report.bySample.two.status).toBe('incomplete')
    expect(report.grades[0].incomplete).toBe(1)
    expect(report.grades[0].results).toBe(1)
  })

  it('ignores sets not yet crushed at 28 days', () => {
    const report = cubeAcceptance([{ id: 'curing', grade: 'M25', fckRequiredMpa: '25.00', castDate: '2026-12-01' }])
    expect(report.grades).toEqual([])
    expect(report.bySample.curing).toBeUndefined()
  })

  it('judges each grade on its own', () => {
    const report = cubeAcceptance([
      at('a1', 'M25', 1, 30), at('b1', 'M30', 1, 20),
    ])
    expect(report.grades.map(g => [g.grade, g.verdict])).toEqual([['M25', 'pending'], ['M30', 'fails']])
    expect(report.bySample.b1.status).toBe('below_individual')
  })

  it('uses the grade’s own standard deviation once thirty results establish it', () => {
    // Thirty results alternating 30 and 34: σ ≈ 2.03, so 0.825σ = 1.68 → 1.5,
    // and the + 3 margin governs. Twenty-nine still use Table 8's 4.0.
    const rows = Array.from({ length: 30 }, (_, i) =>
      set(`r${i}`, 'M25', `2026-0${1 + Math.floor(i / 28)}-${String((i % 28) + 1).padStart(2, '0')}`, Array(3).fill(i % 2 ? 34 : 30)))
    const before = cubeAcceptance(rows.slice(0, 29)).grades[0]
    expect(before.sigmaSource).toBe('assumed')
    expect(before.groupMinMean).toBe(28.5)
    const after = cubeAcceptance(rows).grades[0]
    expect(after.sigmaSource).toBe('established')
    expect(after.sigma).toBeCloseTo(2.03, 2)
    expect(after.groupMinMean).toBe(28)
    expect(IS456_ACCEPTANCE.establishedAfter).toBe(30)
  })
})
