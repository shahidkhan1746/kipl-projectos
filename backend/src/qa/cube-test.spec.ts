jest.mock('../storage/storage.service', () => ({
  StorageService: class StorageService {},
}))

import { QaService } from './qa.service'
import { ConcreteStrengthPredictorService } from './services/concrete-strength-predictor.service'

describe('QaService - Cube Tests Laboratory', () => {
  let service: QaService
  let cubeRepo: any
  let concretePredictor: ConcreteStrengthPredictorService
  let cubesInDb: any[]

  beforeEach(() => {
    cubesInDb = []

    cubeRepo = {
      create: jest.fn((dto: any) => ({
        id: `cube-${Date.now()}-${Math.random()}`,
        ...dto,
        createdAt: new Date(),
      })),
      save: jest.fn(async (item: any) => {
        const idx = cubesInDb.findIndex(c => c.id === item.id)
        if (idx >= 0) {
          cubesInDb[idx] = { ...cubesInDb[idx], ...item }
          return cubesInDb[idx]
        }
        cubesInDb.push(item)
        return item
      }),
      findOne: jest.fn(async ({ where }: any) => {
        return cubesInDb.find(c => Object.entries(where).every(([k, v]) => c[k] === v)) || null
      }),
      delete: jest.fn(async (id: string) => {
        cubesInDb = cubesInDb.filter(c => c.id !== id)
      }),
      createQueryBuilder: jest.fn(() => ({
        where: jest.fn().mockReturnThis(),
        andWhere: jest.fn().mockReturnThis(),
        orderBy: jest.fn().mockReturnThis(),
        addOrderBy: jest.fn().mockReturnThis(),
        getMany: jest.fn(async () => [...cubesInDb]),
      })),
    }

    concretePredictor = new ConcreteStrengthPredictorService()

    service = new QaService(
      {} as any, // clRepo
      {} as any, // inRepo
      {} as any, // ncrRepo
      cubeRepo,
      concretePredictor,
    )
  })

  it('creates a new cube test set with auto-calculated 7d and 28d dates and required fck', async () => {
    const cube = await service.createCubeTest({
      projectId: 'proj-1',
      sampleCode: 'CUBE-M25-001',
      pourLocation: 'Dal STP - Aeration Tank 2',
      structureElement: 'Raft Foundation',
      grade: 'M25',
      cementType: 'OPC_53',
      castDate: '2026-09-01',
    })

    expect(cube.id).toBeDefined()
    expect(cube.fckRequiredMpa).toBe(25.0)
    expect(cube.test7dDate).toBe('2026-09-08')
    expect(cube.test28dDate).toBe('2026-09-29')
    expect(cube.status7d).toBe('PENDING')
    expect(cube.status28d).toBe('PENDING')
    expect(cube.overallStatus).toBe('CAST')
    expect(cubesInDb).toHaveLength(1)
  })

  it('refuses a grade it has no target strength for, rather than judging it as M25', async () => {
    await expect(service.createCubeTest({ projectId: 'proj-1', sampleCode: 'X-1', pourLocation: 'IPS-1', grade: 'M60', castDate: '2026-09-01' }))
      .rejects.toThrow('Grade M60 is not one the register knows')
    expect(cubesInDb).toHaveLength(0)
  })

  it('refuses a fourth load, which used to be averaged in and not kept', async () => {
    const c = await service.createCubeTest({ projectId: 'proj-1', sampleCode: 'L-1', pourLocation: 'IPS-1', grade: 'M25', castDate: '2026-09-01' })
    await expect(service.record7DayBreak(c.id, { loads7dKn: [400, 410, 405, 300] })).rejects.toThrow('give three loads, not 4')
    await expect(service.record28DayBreak(c.id, { loads28dKn: [600, 610, 605, 500] })).rejects.toThrow('give three loads, not 4')
  })

  it('refuses a 28-day break before the 28th day, which acceptance would count', async () => {
    const c = await service.createCubeTest({ projectId: 'proj-1', sampleCode: 'E-1', pourLocation: 'IPS-1', grade: 'M25', castDate: '2026-09-01' })
    await expect(service.record28DayBreak(c.id, { loads28dKn: [600, 610, 605], breakDate: '2026-09-20' }))
      .rejects.toThrow('falls on 2026-09-29; 2026-09-20 is too early')
    const done = await service.record28DayBreak(c.id, { loads28dKn: [600, 610, 605], breakDate: '2026-09-29' })
    expect(done.break28dDate).toBe('2026-09-29')
  })

  it('records a cast once when the same set is sent again', async () => {
    const cast = {
      projectId: 'proj-1',
      sampleCode: 'C-014',
      pourLocation: 'Aeration Tank 1, raft bay 3',
      grade: 'M25',
      castDate: '2026-12-09',
    }
    const first = await service.createCubeTest(cast)
    // The app's offline queue replaying a POST whose reply was lost.
    const again = await service.createCubeTest(cast)
    expect(again.id).toBe(first.id)
    expect(cubesInDb).toHaveLength(1)
    // Same number, another pour: a different set, not merged into the first.
    await service.createCubeTest({ ...cast, pourLocation: 'Inlet chamber walls' })
    expect(cubesInDb).toHaveLength(2)
  })

  it('records 7-day break, converts kN to MPa, predicts 28d strength, and marks ON_TRACK', async () => {
    const created = await service.createCubeTest({
      projectId: 'proj-1',
      sampleCode: 'CUBE-M25-002',
      pourLocation: 'Dal STP - Raft Bay 1',
      grade: 'M25',
      castDate: '2026-09-01',
    })

    // 450 kN on 150mm cube = 450,000 / 22,500 = 20.0 MPa (which is ~80% of 25 MPa, well above 7d target)
    const updated = await service.record7DayBreak(created.id, {
      loads7dKn: [450, 455, 445],
    })

    expect(updated.avgStrength7dMpa).toBeCloseTo(20.0, 1)
    expect(updated.predicted28dMpa).toBeGreaterThanOrEqual(25.0)
    expect(updated.status7d).toBe('ON_TRACK')
    expect(updated.overallStatus).toBe('7D_TESTED')
  })

  it('flags 7-day break as AT_RISK or FAILED if crushing load is too low', async () => {
    const created = await service.createCubeTest({
      projectId: 'proj-1',
      sampleCode: 'CUBE-M25-WEAK',
      pourLocation: 'Culvert Wall',
      grade: 'M25',
      castDate: '2026-09-01',
    })

    // Very low load: 200 kN = 8.89 MPa at 7 days for M25 (projected to fail 28-day 25 MPa requirement)
    const updated = await service.record7DayBreak(created.id, {
      loads7dKn: [200, 205, 195],
    })

    expect(updated.avgStrength7dMpa).toBeLessThan(12.0)
    expect(updated.predicted28dMpa).toBeLessThan(25.0)
    expect(['AT_RISK', 'FAILED']).toContain(updated.status7d)
  })

  it('records 28-day break and evaluates characteristic compliance PASSED', async () => {
    const created = await service.createCubeTest({
      projectId: 'proj-1',
      sampleCode: 'CUBE-M25-FINAL',
      pourLocation: 'Slab Pour S-12',
      grade: 'M25',
      castDate: '2026-08-01',
    })

    // 600 kN = 26.67 MPa on 150mm cube (> 25.0 MPa required)
    const updated = await service.record28DayBreak(created.id, {
      loads28dKn: [600, 610, 595],
    })

    expect(updated.avgStrength28dMpa).toBeGreaterThanOrEqual(25.0)
    expect(updated.status28d).toBe('PASSED')
    expect(updated.overallStatus).toBe('COMPLETED_PASSED')
  })

  it('records 28-day break and evaluates FAILED if average strength is below fck', async () => {
    const created = await service.createCubeTest({
      projectId: 'proj-1',
      sampleCode: 'CUBE-M25-FAIL',
      pourLocation: 'Column C-4',
      grade: 'M25',
      castDate: '2026-08-01',
    })

    // 500 kN = 22.22 MPa (< 25.0 MPa required)
    const updated = await service.record28DayBreak(created.id, {
      loads28dKn: [500, 505, 495],
    })

    expect(updated.avgStrength28dMpa).toBeLessThan(25.0)
    expect(updated.status28d).toBe('FAILED')
    expect(updated.overallStatus).toBe('COMPLETED_FAILED')
  })

  describe('listCubeTests response contract', () => {
    it('carries a derived stage and atRisk flag on every row', async () => {
      // The client cannot recompute this from three status columns without
      // reimplementing cubeStage, which is how the two drifted apart.
      await service.createCubeTest({
        projectId: 'proj-1', sampleCode: 'CUB-1', pourLocation: 'IPS-1',
        grade: 'M25', castDate: '2026-09-23',
      })

      const res = await service.listCubeTests('proj-1')

      expect(Array.isArray(res.items)).toBe(true)
      expect(res.items[0]).toHaveProperty('stage')
      expect(res.items[0]).toHaveProperty('atRisk', false)
      expect(res.items[0].sampleCode).toBe('CUB-1')
    })

    it('judges 28-day results by IS 456 over the whole register, whatever the filter', async () => {
      const days = ['2026-09-01', '2026-09-02', '2026-09-03', '2026-09-04']
      for (const [i, castDate] of days.entries()) {
        const c = await service.createCubeTest({ projectId: 'proj-1', sampleCode: `G-${i + 1}`, pourLocation: 'IPS-1', grade: 'M25', castDate })
        // 25.4 MPa each: every set reaches fck, the group of four does not reach 28.5.
        await service.record28DayBreak(c.id, { loads28dKn: [571.5, 571.5, 571.5] })
      }

      const res = await service.listCubeTests('proj-1', '7D_DUE')

      expect(res.items).toEqual([])
      expect(res.acceptance.grades).toHaveLength(1)
      expect(res.acceptance.grades[0]).toMatchObject({ grade: 'M25', groupMinMean: 28.5, individualMin: 22, verdict: 'fails' })
      const all = await service.listCubeTests('proj-1')
      expect(all.items.map((i: any) => i.acceptance?.status)).toEqual(['group_fails', 'group_fails', 'group_fails', 'group_fails'])
    })

    it('counts due breaks off the stage rather than the raw status columns', async () => {
      const cast = new Date(Date.now() - 10 * 86400000).toISOString().split('T')[0]
      await service.createCubeTest({
        projectId: 'proj-1', sampleCode: 'CUB-OVERDUE', pourLocation: 'IPS-1',
        grade: 'M25', castDate: cast,
      })

      const res = await service.listCubeTests('proj-1')

      expect(res.items[0].stage).toBe('7D_DUE')
      expect(res.stats.pending7d).toBe(1)
      expect(res.stats.totalSets).toBe(1)
    })

    it('filters on the derived stage the list exposes, and keeps the stats register-wide', async () => {
      const overdue = new Date(Date.now() - 10 * 86400000).toISOString().split('T')[0]
      const fresh = new Date().toISOString().split('T')[0]
      await service.createCubeTest({ projectId: 'proj-1', sampleCode: 'DUE', pourLocation: 'IPS-1', grade: 'M25', castDate: overdue })
      await service.createCubeTest({ projectId: 'proj-1', sampleCode: 'NEW', pourLocation: 'IPS-1', grade: 'M25', castDate: fresh })

      // 7D_DUE is never stored — it only exists once the stage is derived.
      const res = await service.listCubeTests('proj-1', '7D_DUE')

      expect(res.items.map((i: any) => i.sampleCode)).toEqual(['DUE'])
      expect(res.stats.totalSets).toBe(2)
      expect(res.stats.pending7d).toBe(1)
    })

    it('reports no pass rate until a cube has actually been crushed at 28 days', async () => {
      // '100.0' claimed a perfect record for a register in which nothing had
      // been tested, which reads as a green light on the QA dashboard.
      await service.createCubeTest({
        projectId: 'proj-1', sampleCode: 'CUB-2', pourLocation: 'IPS-1',
        grade: 'M25', castDate: '2026-09-23',
      })

      const res = await service.listCubeTests('proj-1')

      expect(res.stats.passRate).toBeNull()
      expect(res.stats.completedPassed).toBe(0)
      expect(res.stats.completedFailed).toBe(0)
    })

    it('stores the pour record the form collects instead of discarding it', async () => {
      const cube: any = await service.createCubeTest({
        projectId: 'proj-1', sampleCode: 'CUB-3', pourLocation: 'Habak IPS, Ch 0+150',
        structureElement: 'Wet Well Raft Bay-2', grade: 'M30', castDate: '2026-09-24',
        cementBrand: 'UltraTech', waterCementRatio: 0.45, slumpMm: 100,
        cubeCount: 6, mixType: 'design',
      })

      expect(cube.cementBrand).toBe('UltraTech')
      expect(cube.waterCementRatio).toBe(0.45)
      expect(cube.slumpMm).toBe(100)
      expect(cube.cubeCount).toBe(6)
      expect(cube.mixType).toBe('design')
    })

    it('records when a cube was actually crushed, not only when it was due', async () => {
      const cube: any = await service.createCubeTest({
        projectId: 'proj-1', sampleCode: 'CUB-4', pourLocation: 'IPS-1',
        grade: 'M25', castDate: '2026-09-01',
      })

      // Due 2026-09-08, crushed late on the 11th. Both facts matter under IS 516.
      const broken: any = await service.record7DayBreak(cube.id, {
        loads7dKn: [420, 430, 425], breakDate: '2026-09-11', technicianName: 'S. Khan',
      })

      expect(broken.test7dDate).toBe('2026-09-08')
      expect(broken.break7dDate).toBe('2026-09-11')
      expect(broken.technicianName).toBe('S. Khan')
    })

    it('defaults the break date to today when the lab did not state one', async () => {
      const cube: any = await service.createCubeTest({
        projectId: 'proj-1', sampleCode: 'CUB-5', pourLocation: 'IPS-1',
        grade: 'M25', castDate: '2026-09-01',
      })
      const broken: any = await service.record28DayBreak(cube.id, { loads28dKn: [600, 610, 605] })
      expect(broken.break28dDate).toBe(new Date().toISOString().split('T')[0])
    })
  })

  describe('the handwritten register: S.No, weights, signatures', () => {
    const set = { projectId: 'proj-1', pourLocation: 'Blower Room P-01, P-02', grade: 'M30', castDate: '2026-09-15' }

    it('names a set REG-024 from its S.No when no sample code is given', async () => {
      const c = await service.createCubeTest({ ...set, sampleCode: '', registerNo: 24 })
      expect(c.sampleCode).toBe('REG-024')
      expect(c.registerNo).toBe(24)
    })

    it('refuses an S.No another set already has, and says which', async () => {
      await service.createCubeTest({ ...set, sampleCode: 'A', registerNo: 24 })
      await expect(service.createCubeTest({ ...set, sampleCode: 'B', pourLocation: 'SBR raft', registerNo: 24 }))
        .rejects.toThrow('Register S.No 24 is already set A')
    })

    it('stores each cube weight beside its load, in grams, at the break', async () => {
      const c = await service.createCubeTest({ ...set, sampleCode: 'REG-024', registerNo: 24 })
      const u = await service.record7DayBreak(c.id, { loads7dKn: [510, 530, 500], weights7dG: [8240, '8.192', 8224], breakDate: '2026-09-22', signedKipl: true })
      expect([u.weight7d1G, u.weight7d2G, u.weight7d3G]).toEqual([8240, 8192, 8224])
      expect(u.avgStrength7dMpa).toBe(22.82)
      expect(u.signedKipl7d).toBe(true)
      await expect(service.record7DayBreak(c.id, { loads7dKn: [510, 0, 500], weights7dG: [8240, 8192, 8224] }))
        .rejects.toThrow('Cube 2 has a weight but no crushing load')
    })

    it('takes UEED’s signature and late weights without touching the result', async () => {
      const c = await service.createCubeTest({ ...set, sampleCode: 'REG-024', registerNo: 24 })
      await service.record7DayBreak(c.id, { loads7dKn: [510, 530, 500], breakDate: '2026-09-22' })
      await service.record28DayBreak(c.id, { loads28dKn: [790, 810, 760], breakDate: '2026-10-13' })
      const u = await service.updateCubeRegister(c.id, { weights28dG: [8321, 8290, 8271], signedUeed28d: true })
      expect([u.weight28d1G, u.weight28d2G, u.weight28d3G]).toEqual([8321, 8290, 8271])
      expect(u.signedUeed28d).toBe(true)
      expect(u.avgStrength28dMpa).toBe(34.96)
      expect(u.overallStatus).toBe('COMPLETED_PASSED')
    })

    it('has nothing to sign or weigh before the cubes are crushed', async () => {
      const c = await service.createCubeTest({ ...set, sampleCode: 'REG-028', registerNo: 28 })
      await expect(service.updateCubeRegister(c.id, { signedKipl7d: true })).rejects.toThrow('Nothing to sign yet')
      await expect(service.updateCubeRegister(c.id, { weights7dG: [8240] })).rejects.toThrow('has not been crushed')
      await expect(service.updateCubeRegister(c.id, { registerNo: '2.5' })).rejects.toThrow('whole number')
    })
  })

  describe('correcting a break already in the register', () => {
    const set = { projectId: 'proj-1', pourLocation: 'SBR raft', grade: 'M30', castDate: '2026-09-15' }
    const first = { loads7dKn: [510, 530, 500], weights7dG: [8240, 8192, 8224], breakDate: '2026-09-22', signedKipl: true, signedUeed: true }

    it('takes "false" as no, and refuses what is neither yes nor no', async () => {
      const c = await service.createCubeTest({ ...set, sampleCode: 'REG-030', registerNo: 30 })
      await service.record7DayBreak(c.id, { loads7dKn: [510, 530, 500], breakDate: '2026-09-22' })
      const u = await service.updateCubeRegister(c.id, { signedKipl7d: 'false', signedUeed7d: 'true' })
      expect(u.signedKipl7d).toBe(false)
      expect(u.signedUeed7d).toBe(true)
      await expect(service.updateCubeRegister(c.id, { signedKipl7d: 'yes' })).rejects.toThrow('signedKipl7d must be true or false')
      await expect(service.record7DayBreak(c.id, { loads7dKn: [510, 530, 500], signedKipl: 'false' }))
        .resolves.toMatchObject({ signedKipl7d: false })
    })

    it('keeps the weights when a load is corrected and the weights are not sent again', async () => {
      const c = await service.createCubeTest({ ...set, sampleCode: 'REG-031', registerNo: 31 })
      await service.record7DayBreak(c.id, first)
      const u = await service.record7DayBreak(c.id, { loads7dKn: [510, 520, 500], breakDate: '2026-09-22' })
      expect([u.weight7d1G, u.weight7d2G, u.weight7d3G]).toEqual([8240, 8192, 8224])
      expect(u.load7d2Kn).toBe(520)
    })

    it('drops the signatures when the numbers change, even with the old ticks sent back', async () => {
      const c = await service.createCubeTest({ ...set, sampleCode: 'REG-032', registerNo: 32 })
      await service.record7DayBreak(c.id, first)
      // The form opens with the old ticks set; a corrected load sends them back.
      const u = await service.record7DayBreak(c.id, { ...first, loads7dKn: [510, 520, 500] })
      expect(u.signedKipl7d).toBe(false)
      expect(u.signedUeed7d).toBe(false)
      // Signed again on the corrected line.
      const signed = await service.updateCubeRegister(c.id, { signedKipl7d: true })
      expect(signed.signedKipl7d).toBe(true)
    })

    it('keeps the signatures when the same break arrives again unchanged', async () => {
      const c = await service.createCubeTest({ ...set, sampleCode: 'REG-033', registerNo: 33 })
      await service.record7DayBreak(c.id, first)
      // The app's offline queue replays a POST whose reply was lost; decimals come back from Postgres as strings.
      Object.assign(cubesInDb.find(x => x.id === c.id), { load7d1Kn: '510.00', weight7d1G: '8240.0' })
      const u = await service.record7DayBreak(c.id, first)
      expect(u.signedKipl7d).toBe(true)
      expect(u.signedUeed7d).toBe(true)
    })

    it('keeps the day crushed when a correction does not give one', async () => {
      const c = await service.createCubeTest({ ...set, sampleCode: 'REG-034', registerNo: 34 })
      await service.record7DayBreak(c.id, first)
      await service.record28DayBreak(c.id, { loads28dKn: [790, 810, 760], breakDate: '2026-10-13' })
      const u7 = await service.record7DayBreak(c.id, { loads7dKn: [510, 520, 500] })
      expect(u7.break7dDate).toBe('2026-09-22')
      const u28 = await service.record28DayBreak(c.id, { loads28dKn: [790, 800, 760] })
      expect(u28.break28dDate).toBe('2026-10-13')
    })

    it('leaves the 28-day outcome alone when the 7-day line is corrected after it', async () => {
      const c = await service.createCubeTest({ ...set, sampleCode: 'REG-035', registerNo: 35 })
      await service.record7DayBreak(c.id, first)
      await service.record28DayBreak(c.id, { loads28dKn: [790, 810, 760], breakDate: '2026-10-13' })
      const u = await service.record7DayBreak(c.id, { loads7dKn: [510, 520, 500] })
      expect(u.overallStatus).toBe('COMPLETED_PASSED')
    })

    it('answers an S.No taken a moment earlier by someone else with a conflict, not a 500', async () => {
      const clash = Object.assign(new Error('duplicate key value violates unique constraint "uq_qa_cube_tests_register_no"'), {
        code: '23505', constraint: 'uq_qa_cube_tests_register_no',
      })
      cubeRepo.save.mockRejectedValueOnce(clash)
      await expect(service.createCubeTest({ ...set, sampleCode: 'REG-036', registerNo: 36 }))
        .rejects.toThrow('Register S.No 36 was taken by another set a moment ago')
      const other = Object.assign(new Error('connection lost'), { code: '57P01' })
      cubeRepo.save.mockRejectedValueOnce(other)
      await expect(service.createCubeTest({ ...set, sampleCode: 'REG-037', registerNo: 37 })).rejects.toBe(other)
    })
  })
})
