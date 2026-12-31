import { Injectable, NotFoundException, BadRequestException, ConflictException, Optional } from '@nestjs/common'
import { EventEmitter2 } from '@nestjs/event-emitter'
import { breakLine, crushedCubes, numOrNull, registerCubes, requestFlag, weightGrams, type BreakLine } from './cube-register'
import { OpsEvents } from '../ops-sync/ops-events'
import { InjectRepository } from '@nestjs/typeorm'
import { In, IsNull, Not, Repository } from 'typeorm'
import { StorageService } from '../storage/storage.service'
import { QaChecklist, ChecklistCategory } from './qa-checklist.entity'
import { QaInspection, InspectionStatus } from './qa-inspection.entity'
import { Ncr, NcrStatus, NcrSeverity } from './ncr.entity'
import { CubeTest } from './cube-test.entity'
import { ConcreteStrengthPredictorService, CONCRETE_GRADE_CONFIGS } from './services/concrete-strength-predictor.service'
import { ConcreteGrade } from './dto/concrete-prediction.dto'
import { resolveListLimit } from '../common/list-limit'
import { cubeStage, cubeAtRisk, type CubeStage } from './cube-status'
import { cubeAcceptance } from './cube-acceptance'
import { QaEquipmentService } from './qa-equipment.service'
import { calibrationOn } from './ctm-calibration'

/** A photo set on one NCR, at raising or at closing. */
const MAX_NCR_PHOTOS = 10

/** Web links only: an upload's URL, never a data: or javascript: string. */
function photoList(value: unknown): string[] {
  if (!Array.isArray(value)) return []
  return value
    .filter((u): u is string => typeof u === 'string' && /^https?:\/\/\S+$/i.test(u.trim()) && u.length <= 2048)
    .map(u => u.trim())
    .slice(0, MAX_NCR_PHOTOS)
}

function textOrNull(value: unknown): string | null {
  if (typeof value !== 'string') return null
  const t = value.trim()
  return t ? t : null
}

function dateOrNull(value: unknown): string | null {
  return typeof value === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(value.trim()) ? value.trim() : null
}

// Pre-loaded checklists based on tender specifications
const DEFAULT_CHECKLISTS = [
  {
    title: 'Pipe Laying — Pre-Laying Inspection',
    category: ChecklistCategory.PIPE_LAYING,
    workItem: 'RCC NP3 Pipe Laying',
    isTemplate: true,
    items: [
      { id:'pl1', question:'Trench excavated to correct width and depth as per drawing?', required:true, referenceSpec:'Clause 6.0 SCC' },
      { id:'pl2', question:'Trench bottom properly levelled and compacted?', required:true },
      { id:'pl3', question:'PCC bedding (1:4:8) laid to specified thickness?', required:true, referenceSpec:'BOQ Item 4.4.7' },
      { id:'pl4', question:'Pipe class (NP3) and diameter verified against drawing?', required:true },
      { id:'pl5', question:'Rubber gasket joints inspected and lubricated?', required:true },
      { id:'pl6', question:'Pipe laid to correct gradient — checked with level?', required:true },
      { id:'pl7', question:'Timbering/shoring provided where depth >1.5m?', required:true, referenceSpec:'Safety Clause' },
      { id:'pl8', question:'Traffic barricading and night lamps in place?', required:true },
    ],
  },
  {
    title: 'Pipe Laying — Post-Laying & Backfilling',
    category: ChecklistCategory.PIPE_LAYING,
    workItem: 'RCC NP3 Pipe Laying',
    isTemplate: true,
    items: [
      { id:'pb1', question:'Sectional flow test conducted and passed?', required:true, referenceSpec:'Clause 23.3 — 10% payment milestone' },
      { id:'pb2', question:'Backfilling done in 20cm layers with proper compaction?', required:true, referenceSpec:'BOQ Item 2.11' },
      { id:'pb3', question:'Surplus earth disposed within 8km as per BOQ?', required:true },
      { id:'pb4', question:'Temporary road reinstatement done?', required:true },
      { id:'pb5', question:'Pipe protected from damage during backfilling?', required:true },
    ],
  },
  {
    title: 'Manhole Construction — Pre-Pour Check',
    category: ChecklistCategory.MANHOLE,
    workItem: 'RCC Manholes',
    isTemplate: true,
    items: [
      { id:'mh1', question:'Excavation to correct depth and dia as per drawing?', required:true },
      { id:'mh2', question:'PCC base laid to correct thickness?', required:true },
      { id:'mh3', question:'Reinforcement as per approved drawing — dia and spacing?', required:true },
      { id:'mh4', question:'Shuttering properly fixed and leak-free?', required:true },
      { id:'mh5', question:'Cover slab reinforcement and embedments correct?', required:true },
      { id:'mh6', question:'M25 RCC mix design approved by UEED?', required:true, referenceSpec:'IS 456-2000, Clause 9' },
      { id:'mh7', question:'CI footrests positioned at correct spacing?', required:true },
    ],
  },
  {
    title: 'Concrete Pour — M25 RCC',
    category: ChecklistCategory.CONCRETE,
    workItem: 'RCC Work',
    isTemplate: true,
    items: [
      { id:'cc1', question:'RMC transit mixer batch ticket verified?', required:true, referenceSpec:'IS 456-2000' },
      { id:'cc2', question:'Slump test done — within acceptable range?', required:true },
      { id:'cc3', question:'Cube samples taken (3 cubes per pour)?', required:true },
      { id:'cc4', question:'Vibration done properly — no segregation?', required:true },
      { id:'cc5', question:'Pour done in one continuous operation?', required:true },
      { id:'cc6', question:'Curing arrangement in place (water/cover)?', required:true, referenceSpec:'Min 10 days curing' },
    ],
  },
  {
    title: 'Material Inspection — Incoming',
    category: ChecklistCategory.MATERIAL,
    workItem: 'Material Receipt',
    isTemplate: true,
    items: [
      { id:'mi1', question:'Cement brand approved — Ultratech/Ambuja/ACC?', required:true, referenceSpec:'Clause 21.23' },
      { id:'mi2', question:'TMT steel — TATA/SAIL/RINL/Jindal brand?', required:true, referenceSpec:'Clause 21.23' },
      { id:'mi3', question:'Test certificates from manufacturer available?', required:true },
      { id:'mi4', question:'Quantity as per delivery challan verified?', required:true },
      { id:'mi5', question:'Material stored properly — cement off ground?', required:true },
    ],
  },
  {
    title: 'Sectional Flow Testing — Sewer Network',
    category: ChecklistCategory.TESTING,
    workItem: 'Sewer Testing',
    isTemplate: true,
    items: [
      { id:'sf1', question:'Section isolated with plugs at manholes?', required:true },
      { id:'sf2', question:'Section filled with water and held for 30 minutes?', required:true },
      { id:'sf3', question:'Water loss within acceptable limits?', required:true },
      { id:'sf4', question:'All joints checked for leakage?', required:true },
      { id:'sf5', question:'CCTV inspection done for pipe interiors?', required:false },
      { id:'sf6', question:'Test report signed by AEE, UEED?', required:true, referenceSpec:'Clause 23.3 — 10% payment' },
    ],
  },
  {
    title: 'Road Reinstatement — Final',
    category: ChecklistCategory.ROAD_RESTORATION,
    workItem: 'Road Cutting & Reinstatement',
    isTemplate: true,
    items: [
      { id:'rr1', question:'Sub-base compacted to 95% Proctor density?', required:true },
      { id:'rr2', question:'Aggregate base course laid to correct thickness?', required:true },
      { id:'rr3', question:'Bituminous surface matching original road?', required:true, referenceSpec:'BOQ Item 16.14.1' },
      { id:'rr4', question:'Edges of reinstatement properly sealed?', required:true },
      { id:'rr5', question:'Road markings reinstated where applicable?', required:false },
      { id:'rr6', question:'Traffic police clearance obtained?', required:true, referenceSpec:'Clause 20.1' },
    ],
  },
  {
    title: 'Safety Inspection — Daily Site Check',
    category: ChecklistCategory.SAFETY,
    workItem: 'Site Safety',
    isTemplate: true,
    items: [
      { id:'sa1', question:'All excavations barricaded and lit at night?', required:true },
      { id:'sa2', question:'Workers wearing PPE — helmets, boots, gloves?', required:true, referenceSpec:'Labour Safety Clause' },
      { id:'sa3', question:'First Aid box stocked and accessible?', required:true, referenceSpec:'Clause 3.2.2' },
      { id:'sa4', question:'Drinking water provided at site?', required:true, referenceSpec:'Clause 4.1' },
      { id:'sa5', question:'Fire extinguisher available near fuel storage?', required:true },
      { id:'sa6', question:'Emergency contact numbers displayed?', required:true },
    ],
  },
]

@Injectable()
export class QaService {
  constructor(
    @InjectRepository(QaChecklist)  private clRepo:  Repository<QaChecklist>,
    @InjectRepository(QaInspection) private inRepo:  Repository<QaInspection>,
    @InjectRepository(Ncr)          private ncrRepo: Repository<Ncr>,
    @InjectRepository(CubeTest)     private cubeRepo: Repository<CubeTest>,
    @Optional() private readonly concretePredictor?: ConcreteStrengthPredictorService,
    @Optional() private readonly events?: EventEmitter2,
    @Optional() private readonly storage?: StorageService,
    @Optional() private readonly equipment?: QaEquipmentService,
  ) {}

  // ── Seed default checklists ─────────────────────────────
  async seedChecklists(projectId: string): Promise<{ seeded: number }> {
    const existing = await this.clRepo.count({ where: { projectId, isTemplate: true } })
    if (existing > 0) return { seeded: 0 }
    const items = DEFAULT_CHECKLISTS.map(c => this.clRepo.create({ ...c, projectId }))
    await this.clRepo.save(items)
    return { seeded: items.length }
  }

  // ── Checklists ──────────────────────────────────────────
  async listChecklists(projectId: string, category?: string) {
    const qb = this.clRepo.createQueryBuilder('c')
      .where('c.projectId = :pid', { pid: projectId })
      .andWhere('c.isActive = true')
      .orderBy('c.category', 'ASC')
    if (category) qb.andWhere('c.category = :cat', { cat: category })
    return qb.getMany()
  }

  async createChecklist(data: Partial<QaChecklist>): Promise<QaChecklist> {
    return this.clRepo.save(this.clRepo.create(data))
  }

  async getChecklist(id: string): Promise<QaChecklist> {
    const c = await this.clRepo.findOne({ where: { id } })
    if (!c) throw new NotFoundException('Checklist not found')
    return c
  }

  // ── Inspections ─────────────────────────────────────────
  async createInspection(data: any): Promise<QaInspection> {
    if (data.responses !== undefined && !Array.isArray(data.responses)) {
      throw new BadRequestException('responses must be an array')
    }
    const responses = data.responses ?? []
    if (responses.some((r: any) => !['pass', 'fail', 'na'].includes(r?.result))) {
      throw new BadRequestException('Inspection responses contain an invalid result')
    }
    if (!data.projectId) throw new BadRequestException('projectId is required')
    if (!data.workItem) throw new BadRequestException('workItem is required')
    if (!data.inspectedBy) throw new BadRequestException('inspectedBy is required')
    const passCount = responses.filter((r: any) => r.result === 'pass').length
    const failCount = responses.filter((r: any) => r.result === 'fail').length
    const naCount   = responses.filter((r: any) => r.result === 'na').length
    let overallResult = InspectionStatus.DRAFT
    if (data.submitted) {
      overallResult = failCount === 0 ? InspectionStatus.PASSED
        : failCount <= 2 ? InspectionStatus.CONDITIONAL
        : InspectionStatus.FAILED
    }
    const pending = data.pendingPhotos
    const rest = { ...data }
    delete rest.pendingPhotos
    const extraPhotos = this.storage ? await this.storage.ingestPendingPhotos(pending, 'qa') : []
    const photos = [...(Array.isArray(rest.photos) ? rest.photos : []), ...extraPhotos]
    return (this.inRepo.save(this.inRepo.create({
      ...rest, photos, passCount, failCount, naCount, overallResult,
    })) as any) as any
  }

  async listInspections(p: { projectId?: string; workItem?: string; result?: string; fromDate?: string; toDate?: string; limit?: string | number }) {
    const qb = this.inRepo.createQueryBuilder('i').orderBy('i.date', 'DESC')
    if (p.projectId) qb.andWhere('i.projectId = :pid', { pid: p.projectId })
    if (p.workItem)  qb.andWhere('i.workItem ILIKE :w', { w: '%'+p.workItem+'%' })
    if (p.result)    qb.andWhere('i.overallResult = :r', { r: p.result })
    if (p.fromDate)  qb.andWhere('i.date >= :from', { from: p.fromDate })
    if (p.toDate)    qb.andWhere('i.date <= :to', { to: p.toDate })
    return qb.take(resolveListLimit(p.limit)).getMany()
  }

  async getInspection(id: string): Promise<QaInspection> {
    const i = await this.inRepo.findOne({ where: { id } })
    if (!i) throw new NotFoundException('Inspection not found')
    return i
  }

  async updateInspection(id: string, data: any): Promise<QaInspection> {
    await this.getInspection(id)
    const updateData = { ...data }
    if (data.responses !== undefined) {
      if (!Array.isArray(data.responses)) {
        throw new BadRequestException('responses must be an array')
      }
      if (data.responses.some((r: any) => !['pass', 'fail', 'na'].includes(r?.result))) {
        throw new BadRequestException('Inspection responses contain an invalid result')
      }
      const passCount = data.responses.filter((r: any) => r.result === 'pass').length
      const failCount = data.responses.filter((r: any) => r.result === 'fail').length
      const naCount = data.responses.filter((r: any) => r.result === 'na').length
      updateData.passCount = passCount
      updateData.failCount = failCount
      updateData.naCount = naCount
      updateData.overallResult = failCount === 0
        ? InspectionStatus.PASSED
        : failCount <= 2
          ? InspectionStatus.CONDITIONAL
          : InspectionStatus.FAILED
    }
    await this.inRepo.update(id, updateData)
    return this.getInspection(id)
  }

  // ── NCRs ────────────────────────────────────────────────
  async createNcr(data: any): Promise<Ncr> {
    if (!data.projectId) throw new BadRequestException('projectId is required')
    if (!data.workItem?.trim()) throw new BadRequestException('workItem is required')
    if (!data.description?.trim()) throw new BadRequestException('description is required')
    // The same form again: replayed from the app's offline queue, or resent
    // after a reply lost on site. Answer with the NCR it already raised.
    const requestKey = typeof data.requestKey === 'string' && /^[A-Za-z0-9-]{8,64}$/.test(data.requestKey) ? data.requestKey : null
    const replay = () => requestKey ? this.ncrRepo.findOne({ where: { projectId: data.projectId, requestKey } }) : Promise.resolve(null)
    const already = await replay()
    if (already) return already
    // Auto-generate NCR number
    const count = await this.ncrRepo.count({ where: { projectId: data.projectId } })
    const ncrNo = 'NCR-' + String(count + 1).padStart(4, '0')
    // Only what the person raising it may say. The body used to be saved
    // whole, so a client could raise an NCR already marked verified or closed
    // and walk a major defect past the verify-before-close rule.
    const severity = Object.values(NcrSeverity).includes(data.severity) ? data.severity : NcrSeverity.MINOR
    const offline = this.storage ? await this.storage.ingestPendingPhotos(data.pendingPhotos, 'qa') : []
    let saved: any
    try {
      saved = await this.ncrRepo.save(this.ncrRepo.create({
      projectId: data.projectId,
      requestKey,
      ncrNo,
      date: dateOrNull(data.date) ?? new Date().toISOString().split('T')[0],
      workItem: String(data.workItem).trim(),
      location: textOrNull(data.location),
      description: String(data.description).trim(),
      raisedBy: data.raisedBy,
      severity,
      rootCause: textOrNull(data.rootCause),
      // A blank date from a form is "no target", not a date Postgres rejects.
      targetDate: dateOrNull(data.targetDate),
      inspectionId: textOrNull(data.inspectionId),
      remarks: textOrNull(data.remarks),
      photos: [...photoList(data.photos), ...offline].slice(0, MAX_NCR_PHOTOS),
    } as Partial<Ncr>)) as any
    } catch (error) {
      // Two copies racing: the other one won, and it is the same NCR.
      const won = await replay()
      if (won) return won
      throw error
    }
    this.events?.emit(OpsEvents.NCR_OPENED, saved)
    return saved
  }

  async listNcrs(p: { projectId?: string; status?: string; severity?: string; limit?: string | number }) {
    const qb = this.ncrRepo.createQueryBuilder('n').orderBy('n.date', 'DESC')
    if (p.projectId) qb.andWhere('n.projectId = :pid', { pid: p.projectId })
    if (p.status)    qb.andWhere('n.status = :s', { s: p.status })
    if (p.severity)  qb.andWhere('n.severity = :sev', { sev: p.severity })
    return qb.take(resolveListLimit(p.limit)).getMany()
  }

  async verifyNcr(id: string, verifiedBy: string): Promise<Ncr> {
    // One conditional write: only a live NCR that nobody has verified yet is
    // changed. Read-then-write let two verifiers race, the second replacing
    // the first, and let a verify land on an NCR closed in between.
    const res = await this.ncrRepo.update(
      { id, verifiedBy: IsNull(), status: In([NcrStatus.OPEN, NcrStatus.UNDER_REVIEW]) },
      { verifiedBy, verifiedAt: new Date(), status: NcrStatus.UNDER_REVIEW },
    )
    const after = await this.ncrRepo.findOne({ where: { id } })
    if (!after) throw new NotFoundException('NCR not found')
    if (!res.affected && (after.status === NcrStatus.CLOSED || after.status === NcrStatus.REJECTED)) {
      throw new BadRequestException('This NCR is already ' + after.status)
    }
    // Not affected and still live: someone verified it first, and stays the
    // verifier.
    return after
  }

  async closeNcr(id: string, data: { correctiveAction: string; closedBy: string; rootCause?: string; closurePhotos?: unknown; pendingPhotos?: unknown }): Promise<Ncr> {
    if (!data.correctiveAction?.trim()) throw new BadRequestException('Corrective action is required')
    const existing = await this.ncrRepo.findOne({ where: { id } })
    if (!existing) throw new NotFoundException('NCR not found')
    if (existing.status === NcrStatus.CLOSED) return this.closedAlready(existing, data.closedBy)
    if (existing.status === NcrStatus.REJECTED) throw new BadRequestException('This NCR was rejected')
    const mustVerify = existing.severity === NcrSeverity.MAJOR || existing.severity === NcrSeverity.CRITICAL
    if (mustVerify && !existing.verifiedBy) {
      throw new BadRequestException('Major and critical NCRs must be verified before close')
    }
    if (existing.verifiedBy && existing.verifiedBy === data.closedBy) {
      throw new BadRequestException('The verifier cannot also close this NCR')
    }
    const offline = this.storage ? await this.storage.ingestPendingPhotos(data.pendingPhotos as any[], 'qa') : []
    // Named fields only, as on create: the body was spread straight into the
    // update, so a close could also rewrite the severity or the NCR number.
    const update: Partial<Ncr> = {
      correctiveAction: data.correctiveAction.trim(),
      closedBy: data.closedBy,
      closurePhotos: [...photoList(data.closurePhotos), ...offline].slice(0, MAX_NCR_PHOTOS),
      status: NcrStatus.CLOSED,
      closedDate: new Date().toISOString().split('T')[0],
    }
    const rootCause = textOrNull(data.rootCause)
    if (rootCause) update.rootCause = rootCause
    // Conditional, so two closes racing cannot both write: the second finds
    // it closed. A major NCR stays closable only while it is verified.
    const res = await this.ncrRepo.update(
      { id, status: In([NcrStatus.OPEN, NcrStatus.UNDER_REVIEW]), ...(mustVerify ? { verifiedBy: Not(IsNull()) } : {}) },
      update as any,
    )
    const closed = await this.ncrRepo.findOne({ where: { id } }) as Ncr
    if (!res.affected) {
      if (closed?.status === NcrStatus.CLOSED) return this.closedAlready(closed, data.closedBy)
      throw new ConflictException('This NCR changed while you were closing it. Open it again and retry.')
    }
    this.events?.emit(OpsEvents.NCR_CLOSED, closed)
    return closed
  }

  /**
   * A close for an NCR that is closed already. The same person's close sent
   * again (the app's offline queue, a lost reply) is answered with it as it
   * stands. Anyone else's would otherwise report success while their
   * correction and photos went nowhere, so they are told.
   */
  private closedAlready(ncr: Ncr, closedBy: string): Ncr {
    if (ncr.closedBy && ncr.closedBy === closedBy) return ncr
    throw new ConflictException(`${ncr.ncrNo} was already closed${ncr.closedDate ? ' on ' + ncr.closedDate : ''} by someone else, so this correction was not recorded.`)
  }

  // ── Dashboard ────────────────────────────────────────────
  async dashboard(projectId: string) {
    const inspections = await this.listInspections({ projectId })
    const ncrs        = await this.listNcrs({ projectId })
    const passed    = inspections.filter(i => i.overallResult === InspectionStatus.PASSED).length
    const failed    = inspections.filter(i => i.overallResult === InspectionStatus.FAILED).length
    const openNcrs  = ncrs.filter(n => n.status === NcrStatus.OPEN).length
    const critNcrs  = ncrs.filter(n => n.severity === 'critical' && n.status === NcrStatus.OPEN).length
    return {
      totalInspections: inspections.length,
      passed, failed,
      passRate: inspections.length > 0 ? (passed / inspections.length * 100).toFixed(1) : '0',
      totalNcrs: ncrs.length,
      openNcrs, critNcrs,
      closedNcrs: ncrs.filter(n => n.status === NcrStatus.CLOSED).length,
    }
  }

  // ── Cube Testing Laboratory ───────────────────────────────
  async listCubeTests(projectId: string, status?: string) {
    const qb = this.cubeRepo.createQueryBuilder('c')
      .where('c.projectId = :pid', { pid: projectId })
      .orderBy('c.castDate', 'DESC')
      .addOrderBy('c.createdAt', 'DESC')

    const rows = await qb.getMany()
    const today = new Date().toISOString().split('T')[0]

    // The stage is derived once here rather than left to each client to
    // reconstruct from three status columns and two date comparisons.
    // IS 456 judges results in groups of four per grade, so acceptance is
    // worked out over the whole register before any filter narrows it.
    const acceptance = cubeAcceptance(rows)
    // Each break against the site CTM's calibrations: a strength off a
    // machine out of calibration can be set aside.
    const ctm = this.equipment ? await this.equipment.siteCtmCalibrations(projectId) : { equipment: null, calibrations: [] }
    const items = rows.map(row => ({
      ...row,
      stage: cubeStage(row, today),
      atRisk: cubeAtRisk(row),
      acceptance: acceptance.bySample[row.id] ?? null,
      // The handwritten register's lines: weight, density, load and strength
      // for each cube crushed at each age.
      register: {
        cubes7d: registerCubes([row.load7d1Kn, row.load7d2Kn, row.load7d3Kn], [row.weight7d1G, row.weight7d2G, row.weight7d3G]),
        cubes28d: registerCubes([row.load28d1Kn, row.load28d2Kn, row.load28d3Kn], [row.weight28d1G, row.weight28d2G, row.weight28d3G]),
      },
      ctm: {
        break7d: row.break7dDate ? calibrationOn(ctm.calibrations, row.break7dDate) : null,
        break28d: row.break28dDate ? calibrationOn(ctm.calibrations, row.break28dDate) : null,
      },
    }))

    // The filter runs on the derived stage the list exposes (7D_DUE, 28D_DUE…
    // are never stored); a stored status still matches, for older callers.
    // The stats describe the whole register, whatever the filter.
    const shown = status && status !== 'all'
      ? items.filter(i => i.stage === status || i.overallStatus === status)
      : items

    const countStage = (s: CubeStage) => items.filter(i => i.stage === s).length
    const completedPassed = countStage('PASSED')
    const completedFailed = countStage('FAILED')
    const totalTested28d = completedPassed + completedFailed

    return {
      items: shown,
      // IS 456 acceptance: the verdict. completedPassed, completedFailed and
      // passRate below are each set's own mean against fck, kept for older
      // app versions; they are not an IS 456 test and say nothing about it.
      acceptance: { basis: acceptance.basis, grades: acceptance.grades },
      stats: {
        totalSets: items.length,
        pending7d: countStage('7D_DUE'),
        pending28d: countStage('28D_DUE'),
        completedPassed,
        completedFailed,
        atRisk: items.filter(i => i.atRisk).length,
        // No 28-day break yet means no pass rate to report. '100.0' claimed a
        // perfect record for a register in which nothing had been crushed.
        passRate: totalTested28d > 0
          ? ((completedPassed / totalTested28d) * 100).toFixed(1)
          : null,
      },
    }
  }

  async createCubeTest(dto: {
    projectId: string
    sampleCode: string
    pourLocation: string
    structureElement?: string
    grade: string
    cementType?: string
    castDate: string
    batchOrMixId?: string
    curingMethod?: string
    curingTempCelsius?: number
    cementBrand?: string
    waterCementRatio?: number
    slumpMm?: number
    cubeCount?: number
    mixType?: string
    technicianName?: string
    remarks?: string
    /** The handwritten register's S.No for this set. */
    registerNo?: number | string | null
  }) {
    if (!dto.projectId) throw new BadRequestException('Project ID is required')
    // The book identifies a set by its S.No; with one and no code, REG-024.
    const sno = Number(dto.registerNo)
    if (!dto.sampleCode?.trim() && Number.isInteger(sno) && sno > 0) dto = { ...dto, sampleCode: `REG-${String(sno).padStart(3, '0')}` }
    if (!dto.sampleCode) throw new BadRequestException('Sample code is required')
    if (!dto.pourLocation) throw new BadRequestException('Pour location is required')
    if (!dto.grade) throw new BadRequestException('Concrete grade is required')
    if (!dto.castDate) throw new BadRequestException('Cast date is required')

    // The same cast sent again (the app's offline queue replaying a POST whose
    // reply was lost) is answered with the set already recorded. Matched on
    // everything that identifies a pour, so two genuine sets are never merged.
    const same = await this.cubeRepo.findOne({ where: {
      projectId: dto.projectId,
      sampleCode: dto.sampleCode,
      castDate: dto.castDate,
      pourLocation: dto.pourLocation,
      grade: dto.grade,
    } })
    if (same) return same

    const registerNo = await this.freeRegisterNo(dto.projectId, dto.registerNo)

    const config = CONCRETE_GRADE_CONFIGS[dto.grade as ConcreteGrade]
    // An unknown grade used to be stored with M25's 25 MPa, and then judged
    // against it as though it were M25.
    if (!config) {
      throw new BadRequestException(`Grade ${dto.grade} is not one the register knows (${Object.keys(CONCRETE_GRADE_CONFIGS).join(', ')})`)
    }
    const fckRequiredMpa = config.fck

    const cast = new Date(dto.castDate)
    const d7 = new Date(cast)
    d7.setDate(d7.getDate() + 7)
    const d28 = new Date(cast)
    d28.setDate(d28.getDate() + 28)

    const cube = this.cubeRepo.create({
      projectId: dto.projectId,
      sampleCode: dto.sampleCode,
      pourLocation: dto.pourLocation,
      structureElement: dto.structureElement || 'General RCC',
      grade: dto.grade,
      cementType: dto.cementType || 'OPC_53',
      castDate: dto.castDate,
      test7dDate: d7.toISOString().split('T')[0],
      test28dDate: d28.toISOString().split('T')[0],
      batchOrMixId: dto.batchOrMixId,
      curingMethod: dto.curingMethod || 'Water Curing',
      curingTempCelsius: dto.curingTempCelsius ?? 20.0,
      cementBrand: dto.cementBrand,
      waterCementRatio: dto.waterCementRatio,
      slumpMm: dto.slumpMm,
      // IS 456 cl. 15.2: three specimens for the 7-day break and three for the
      // 28-day break.
      cubeCount: dto.cubeCount ?? 6,
      mixType: dto.mixType || 'design',
      fckRequiredMpa,
      status7d: 'PENDING',
      status28d: 'PENDING',
      overallStatus: 'CAST',
      technicianName: dto.technicianName,
      remarks: dto.remarks,
      registerNo,
    })

    return this.saveRegisterEntry(cube)
  }

  /**
   * Saves a set whose S.No was just checked as free. Two people entering the
   * same S.No at once both pass that check; the database's unique index then
   * refuses the second, which is the same answer as the check, not a 500.
   */
  private async saveRegisterEntry(cube: CubeTest): Promise<CubeTest> {
    try {
      return await this.cubeRepo.save(cube)
    } catch (e: any) {
      const code = e?.code ?? e?.driverError?.code
      const constraint = e?.constraint ?? e?.driverError?.constraint
      if (code === '23505' && constraint === 'uq_qa_cube_tests_register_no') {
        throw new ConflictException(`Register S.No ${cube.registerNo} was taken by another set a moment ago. Check the register and choose the next one.`)
      }
      throw e
    }
  }

  /** A yes or no from the request, refused when it is neither (see requestFlag). */
  private flag(value: unknown, name: string): boolean | undefined {
    try {
      return requestFlag(value)
    } catch (e: any) {
      throw new BadRequestException(`${name} ${e?.message ?? 'must be true or false'}`)
    }
  }

  /**
   * Stores one day's break on the set, as a first entry or a correction (see
   * breakLine): what a correction does not restate is kept, and a changed line
   * loses the day's signatures, to be signed again.
   */
  private storeBreak(cube: CubeTest, age: '7d' | '28d', crushed: { loadKn: number; weightG: number | null }[], dto: { weightsSent: boolean; signedKipl: unknown; signedUeed: unknown; date: string }) {
    const signedKipl = this.flag(dto.signedKipl, 'signedKipl')
    const signedUeed = this.flag(dto.signedUeed, 'signedUeed')
    const before: BreakLine = age === '7d'
      ? { loadsKn: [cube.load7d1Kn, cube.load7d2Kn, cube.load7d3Kn].map(numOrNull), weightsG: [cube.weight7d1G, cube.weight7d2G, cube.weight7d3G].map(numOrNull), date: cube.break7dDate ?? null }
      : { loadsKn: [cube.load28d1Kn, cube.load28d2Kn, cube.load28d3Kn].map(numOrNull), weightsG: [cube.weight28d1G, cube.weight28d2G, cube.weight28d3G].map(numOrNull), date: cube.break28dDate ?? null }
    const { line, changed } = breakLine(before, crushed, dto.weightsSent, dto.date)
    const [l1, l2, l3] = line.loadsKn.map(l => l ?? undefined)
    const [w1, w2, w3] = line.weightsG
    const kipl = changed ? false : signedKipl
    const ueed = changed ? false : signedUeed
    if (age === '7d') {
      cube.load7d1Kn = l1; cube.load7d2Kn = l2; cube.load7d3Kn = l3
      cube.weight7d1G = w1; cube.weight7d2G = w2; cube.weight7d3G = w3
      if (kipl !== undefined) cube.signedKipl7d = kipl
      if (ueed !== undefined) cube.signedUeed7d = ueed
      cube.break7dDate = dto.date
    } else {
      cube.load28d1Kn = l1; cube.load28d2Kn = l2; cube.load28d3Kn = l3
      cube.weight28d1G = w1; cube.weight28d2G = w2; cube.weight28d3G = w3
      if (kipl !== undefined) cube.signedKipl28d = kipl
      if (ueed !== undefined) cube.signedUeed28d = ueed
      cube.break28dDate = dto.date
    }
  }

  /**
   * A register S.No as given, checked: a whole number, not already used by
   * another set in the project (the book numbers each set once). Null when
   * none was given.
   */
  private async freeRegisterNo(projectId: string, value: unknown, exceptId?: string): Promise<number | null> {
    if (value === null || value === undefined || value === '') return null
    const n = Number(value)
    if (!Number.isInteger(n) || n <= 0) throw new BadRequestException(`Register S.No must be a whole number, not "${String(value)}"`)
    const taken = await this.cubeRepo.findOne({ where: { projectId, registerNo: n } })
    if (taken && taken.id !== exceptId) {
      throw new ConflictException(`Register S.No ${n} is already set ${taken.sampleCode}, cast ${taken.castDate} at ${taken.pourLocation}`)
    }
    return n
  }

  /** The cubes crushed, each with its weight; a bad weight is the caller's error. */
  private crushed(loads: unknown[] | undefined, weights: unknown[] | undefined) {
    try {
      return crushedCubes(loads ?? [], weights ?? [])
    } catch (e: any) {
      throw new BadRequestException(e?.message ?? 'Invalid cube weights')
    }
  }

  /**
   * The register's own entries for a set: its S.No, the cube weights and the
   * KIPL and UEED signatures. None of them changes a strength or a verdict,
   * so they can be filled in after the cubes are crushed, from the book.
   */
  async updateCubeRegister(id: string, dto: {
    registerNo?: number | string | null
    weights7dG?: unknown[]
    weights28dG?: unknown[]
    signedKipl7d?: unknown
    signedUeed7d?: unknown
    signedKipl28d?: unknown
    signedUeed28d?: unknown
  }) {
    const cube = await this.cubeRepo.findOne({ where: { id } })
    if (!cube) throw new NotFoundException('Cube test record not found')

    if (dto.registerNo !== undefined) cube.registerNo = await this.freeRegisterNo(cube.projectId, dto.registerNo, cube.id)

    // A weight belongs to a cube that was crushed: line i of that day.
    const setWeights = (age: '7d' | '28d', weights: unknown[] | undefined) => {
      if (weights === undefined) return
      const loads = age === '7d' ? [cube.load7d1Kn, cube.load7d2Kn, cube.load7d3Kn] : [cube.load28d1Kn, cube.load28d2Kn, cube.load28d3Kn]
      const grams: (number | null)[] = []
      for (let i = 0; i < 3; i++) {
        let g: number | null
        try { g = weightGrams(weights[i]) } catch (e: any) { throw new BadRequestException(`${age === '7d' ? '7-day' : '28-day'} cube ${i + 1}: ${e?.message}`) }
        if (g != null && !(Number(loads[i]) > 0)) {
          throw new BadRequestException(`The ${age === '7d' ? '7-day' : '28-day'} cube ${i + 1} has not been crushed; record its load first`)
        }
        grams.push(g)
      }
      if (age === '7d') [cube.weight7d1G, cube.weight7d2G, cube.weight7d3G] = grams
      else [cube.weight28d1G, cube.weight28d2G, cube.weight28d3G] = grams
    }
    setWeights('7d', dto.weights7dG)
    setWeights('28d', dto.weights28dG)

    // A signature is against a day's results: there is nothing to sign before the break.
    const sign = (field: 'signedKipl7d' | 'signedUeed7d' | 'signedKipl28d' | 'signedUeed28d', raw: unknown, tested: boolean, day: string) => {
      const value = this.flag(raw, field)
      if (value === undefined) return
      if (value && !tested) throw new BadRequestException(`Nothing to sign yet: the ${day} cubes have not been crushed`)
      cube[field] = value
    }
    sign('signedKipl7d', dto.signedKipl7d, !!cube.break7dDate, '7-day')
    sign('signedUeed7d', dto.signedUeed7d, !!cube.break7dDate, '7-day')
    sign('signedKipl28d', dto.signedKipl28d, !!cube.break28dDate, '28-day')
    sign('signedUeed28d', dto.signedUeed28d, !!cube.break28dDate, '28-day')

    return this.saveRegisterEntry(cube)
  }

  async record7DayBreak(id: string, dto: {
    loads7dKn: number[]
    /** Each cube's weight, grams (or kg), in the same order as the loads. */
    weights7dG?: unknown[]
    signedKipl?: unknown
    signedUeed?: unknown
    curingTempCelsius?: number
    breakDate?: string
    technicianName?: string
    remarks?: string
  }) {
    const cube = await this.cubeRepo.findOne({ where: { id } })
    if (!cube) throw new NotFoundException('Cube test record not found')

    const cubes7d = this.crushed(dto.loads7dKn, dto.weights7dG)
    const loads = cubes7d.map(c => c.loadKn)
    if (loads.length === 0) {
      throw new BadRequestException('At least one positive crushing load (kN) must be provided')
    }
    // Three columns hold them: a fourth was averaged in and then not kept.
    if (loads.length > 3) throw new BadRequestException('A break is three cubes: give three loads, not ' + loads.length)

    const mpaValues = loads.map(l => (this.concretePredictor?.convertLoadToStrengthMpa(l, 150) ?? +( (l * 1000) / 22500 ).toFixed(2)))
    const avgStrength7dMpa = +(mpaValues.reduce((a, b) => a + b, 0) / mpaValues.length).toFixed(2)

    let predicted28dMpa = avgStrength7dMpa * 1.5 // baseline default
    if (this.concretePredictor) {
      const pred = this.concretePredictor.predict28DayStrength({
        grade: cube.grade as any,
        testAgeDays: 7,
        measuredLoadsKn: loads,
        cementType: cube.cementType as any,
        curingTemperatureCelsius: dto.curingTempCelsius ?? cube.curingTempCelsius,
      })
      predicted28dMpa = pred.predicted28dStrengthMpa ?? pred.assessedStrengthMpa
    }

    let status7d = 'ON_TRACK'
    if (predicted28dMpa < cube.fckRequiredMpa * 0.85) {
      status7d = 'FAILED'
    } else if (predicted28dMpa < cube.fckRequiredMpa) {
      status7d = 'AT_RISK'
    }

    // When it was actually crushed, which is not necessarily when it was due;
    // a correction that does not say keeps the day already recorded.
    const date = dto.breakDate || cube.break7dDate || new Date().toISOString().split('T')[0]
    this.storeBreak(cube, '7d', cubes7d, { weightsSent: dto.weights7dG !== undefined, signedKipl: dto.signedKipl, signedUeed: dto.signedUeed, date })
    cube.avgStrength7dMpa = avgStrength7dMpa
    cube.predicted28dMpa = predicted28dMpa
    cube.status7d = status7d
    // Correcting the 7-day line after the 28-day break leaves the set's
    // outcome as the 28-day break decided it.
    if (!cube.break28dDate) cube.overallStatus = '7D_TESTED'
    if (dto.technicianName) cube.technicianName = dto.technicianName
    if (dto.remarks) cube.remarks = cube.remarks ? `${cube.remarks}\n7D: ${dto.remarks}` : dto.remarks

    return this.cubeRepo.save(cube)
  }

  async record28DayBreak(id: string, dto: {
    loads28dKn: number[]
    /** Each cube's weight, grams (or kg), in the same order as the loads. */
    weights28dG?: unknown[]
    signedKipl?: unknown
    signedUeed?: unknown
    breakDate?: string
    technicianName?: string
    remarks?: string
  }) {
    const cube = await this.cubeRepo.findOne({ where: { id } })
    if (!cube) throw new NotFoundException('Cube test record not found')

    const cubes28d = this.crushed(dto.loads28dKn, dto.weights28dG)
    const loads = cubes28d.map(c => c.loadKn)
    if (loads.length === 0) {
      throw new BadRequestException('At least one positive crushing load (kN) must be provided')
    }
    if (loads.length > 3) throw new BadRequestException('A break is three cubes: give three loads, not ' + loads.length)
    // An early crush is not a 28-day result, and IS 456 acceptance would
    // count it as one.
    const crushed = dto.breakDate || cube.break28dDate || new Date().toISOString().split('T')[0]
    if (cube.test28dDate && crushed < cube.test28dDate) {
      throw new BadRequestException(`The 28-day break for this set falls on ${cube.test28dDate}; ${crushed} is too early`)
    }

    const mpaValues = loads.map(l => (this.concretePredictor?.convertLoadToStrengthMpa(l, 150) ?? +( (l * 1000) / 22500 ).toFixed(2)))
    const avgStrength28dMpa = +(mpaValues.reduce((a, b) => a + b, 0) / mpaValues.length).toFixed(2)

    const passed = avgStrength28dMpa >= cube.fckRequiredMpa
    const status28d = passed ? 'PASSED' : 'FAILED'
    const overallStatus = passed ? 'COMPLETED_PASSED' : 'COMPLETED_FAILED'

    this.storeBreak(cube, '28d', cubes28d, { weightsSent: dto.weights28dG !== undefined, signedKipl: dto.signedKipl, signedUeed: dto.signedUeed, date: crushed })
    cube.avgStrength28dMpa = avgStrength28dMpa
    cube.status28d = status28d
    cube.overallStatus = overallStatus
    if (dto.technicianName) cube.technicianName = dto.technicianName
    if (dto.remarks) cube.remarks = cube.remarks ? `${cube.remarks}\n28D: ${dto.remarks}` : dto.remarks

    return this.cubeRepo.save(cube)
  }

  async deleteCubeTest(id: string) {
    const existing = await this.cubeRepo.findOne({ where: { id } })
    if (!existing) throw new NotFoundException('Cube test record not found')
    await this.cubeRepo.delete(id)
    this.events?.emit('kb.entity.deleted', { type: 'cube_test', id })
    return { ok: true }
  }
}
