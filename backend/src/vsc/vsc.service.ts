import { BadRequestException, ForbiddenException, Injectable, NotFoundException, Optional } from '@nestjs/common'
import { InjectRepository } from '@nestjs/typeorm'
import { EventEmitter2 } from '@nestjs/event-emitter'
import { DataSource, Repository } from 'typeorm'
import { ProjectsService } from '../projects/projects.service'
import { User } from '../users/user.entity'
import { VscColumn, VscDailyLog, VscEvent, VscLoadTest, VscWork } from './vsc.entity'
import { VscDailyUpdateDto, VscEventUpdateDto, VscMeasurementsDto, VscQueryDto, VscTestUpdateDto } from './vsc.dto'
import { vscSummary } from './vsc-summary'
import { checkMeasurements, validDate } from './vsc-measurements'

/** Today on site. */
export const siteToday = (now = new Date()) => new Intl.DateTimeFormat('en-CA', { timeZone: 'Asia/Kolkata' }).format(now)


@Injectable()
export class VscService {
  constructor(
    @InjectRepository(VscWork) private readonly works: Repository<VscWork>,
    @InjectRepository(VscColumn) private readonly columns: Repository<VscColumn>,
    @InjectRepository(VscDailyLog) private readonly logs: Repository<VscDailyLog>,
    @InjectRepository(VscLoadTest) private readonly tests: Repository<VscLoadTest>,
    @InjectRepository(VscEvent) private readonly events: Repository<VscEvent>,
    private readonly projects: ProjectsService,
    private readonly dataSource: DataSource,
    @Optional() private readonly emitter?: EventEmitter2,
  ) {}

  /** Project checks here, not only in the guard: an empty assignment list must fail closed. */
  async authorize(projectId: string, user: User) {
    if (!projectId || !user?.id) throw new ForbiddenException('An authenticated project context is required')
    const allowed = await this.projects.allowedProjectIds(user)
    if (allowed !== null && !allowed.includes(projectId)) throw new ForbiddenException('Not assigned to this project')
    await this.projects.findById(projectId, user)
  }

  private workFor(projectId: string) {
    return this.works.findOne({ where: { projectId }, order: { createdAt: 'ASC' } })
  }

  private queueIndex(type: string, id: string, projectId: string) {
    this.emitter?.emit('kb.entity.changed', { type, id, projectId })
  }

  /** The register: the work, the worked-out summary, and every report, test and incident. */
  async register(q: VscQueryDto, user: User) {
    await this.authorize(q.projectId, user)
    const work = await this.workFor(q.projectId)
    if (!work) return { work: null }
    const [logs, cols, tests, events] = await Promise.all([
      this.logs.find({ where: { workId: work.id }, order: { workDate: 'ASC' } }),
      this.columns.find({
        where: { workId: work.id },
        select: { id: true, label: true, isTrial: true, columnNo: true, installedOn: true, dateNote: true, lengthM: true, stoneM3: true },
      }),
      this.tests.find({ where: { workId: work.id }, order: { kind: 'ASC', sequence: 'ASC' } }),
      this.events.find({ where: { workId: work.id }, order: { occurredAt: 'ASC' } }),
    ])
    const summary = vscSummary(work, logs, cols, tests)
    // Columns first named in each day's report, for the daily log.
    const named = new Map<string, number>()
    for (const c of cols) if (!c.isTrial && c.installedOn) named.set(c.installedOn, (named.get(c.installedOn) ?? 0) + 1)
    return {
      work,
      summary,
      daily: logs.map(l => ({ ...l, columnsDated: named.get(l.workDate) ?? 0 })),
      tests,
      events,
    }
  }

  /** Every column with its position and measurements, for the map and the column list. */
  async columnList(q: VscQueryDto, user: User) {
    await this.authorize(q.projectId, user)
    const work = await this.workFor(q.projectId)
    if (!work) return []
    const cols = await this.columns.find({ where: { workId: work.id } })
    return cols
      .sort((a, b) => Number(a.isTrial) - Number(b.isTrial) || (a.columnNo ?? 0) - (b.columnNo ?? 0) || a.label.localeCompare(b.label))
      .map(c => ({
        id: c.id, label: c.label, columnNo: c.columnNo, isTrial: c.isTrial, easting: c.easting, northing: c.northing,
        installedOn: c.installedOn, shift: c.shift, dateSource: c.dateSource, dateNote: c.dateNote,
        depthEglM: c.depthEglM, lengthM: c.lengthM, stoneBuckets: c.stoneBuckets, stoneM3: c.stoneM3, sheetRef: c.sheetRef,
        measuredByName: c.measuredByName, measuredAt: c.measuredAt,
      }))
  }

  /** Rows from the signed daily sheets: all checked first, then saved together or not at all. */
  async saveMeasurements(dto: VscMeasurementsDto, user: User) {
    await this.authorize(dto.projectId, user)
    const work = await this.workFor(dto.projectId)
    if (!work) throw new NotFoundException('No VSC work is set up for this project')
    const existing = await this.columns.find({ where: { workId: work.id } })
    const { changes, errors } = checkMeasurements(dto.rows, existing, { from: work.trialsOn ?? work.startedOn, to: work.completedOn }, siteToday())
    if (dto.dryRun) return { dryRun: true, ready: changes.length, errors }
    if (errors.length) {
      const listed = errors.slice(0, 5).map(e => `Row ${e.row} (${e.label}): ${e.message}`).join(' ')
      const more = errors.length > 5 ? ` …and ${errors.length - 5} more.` : ''
      throw new BadRequestException(`${errors.length} row${errors.length === 1 ? ' needs' : 's need'} fixing; nothing was saved. ${listed}${more}`)
    }
    const at = new Date()
    await this.dataSource.transaction(async m => {
      for (const c of changes) {
        await m.update(VscColumn, { id: c.id, workId: work.id }, {
          installedOn: c.installedOn, shift: c.shift, dateSource: c.dateSource, dateNote: c.dateNote,
          depthEglM: c.depthEglM, lengthM: c.lengthM, stoneBuckets: c.stoneBuckets, stoneM3: c.stoneM3, sheetRef: c.sheetRef,
          measuredByName: user.name ?? user.email ?? null, measuredAt: at,
        })
      }
    })
    this.queueIndex('vsc_work', work.id, work.projectId)
    return { dryRun: false, updated: changes.length, errors: [] }
  }

  /** Puts the whole register into the AI vault again; the indexer works through it in the background. */
  async reindex(q: VscQueryDto, user: User) {
    await this.authorize(q.projectId, user)
    const work = await this.workFor(q.projectId)
    if (!work) throw new NotFoundException('No VSC work is set up for this project')
    this.queueIndex('vsc_register', work.id, work.projectId)
    return { queued: true }
  }

  async updateDaily(id: string, dto: VscDailyUpdateDto, user: User) {
    await this.authorize(dto.projectId, user)
    const log = await this.logs.findOne({ where: { id, projectId: dto.projectId } })
    if (!log) throw new NotFoundException('Daily report not found')
    if (dto.cause !== undefined) log.cause = dto.cause
    if (dto.party !== undefined) log.party = dto.party
    if (dto.remarks !== undefined) log.remarks = dto.remarks?.trim() || null
    if (!log.cause && log.party) throw new BadRequestException('Say what the cause was before putting the day down to anyone.')
    log.updatedByName = user.name ?? user.email ?? null
    const saved = await this.logs.save(log)
    this.queueIndex('vsc_daily', saved.id, saved.projectId)
    this.queueIndex('vsc_work', saved.workId, saved.projectId)
    return saved
  }

  async updateEvent(id: string, dto: VscEventUpdateDto, user: User) {
    await this.authorize(dto.projectId, user)
    const ev = await this.events.findOne({ where: { id, projectId: dto.projectId } })
    if (!ev) throw new NotFoundException('Entry not found')
    if (dto.status !== undefined) ev.status = dto.status
    if (dto.party !== undefined) ev.party = dto.party
    if (dto.followUp !== undefined) ev.followUp = dto.followUp?.trim() || null
    ev.updatedByName = user.name ?? user.email ?? null
    const saved = await this.events.save(ev)
    this.queueIndex('vsc_event', saved.id, saved.projectId)
    return saved
  }

  async updateTest(id: string, dto: VscTestUpdateDto, user: User) {
    await this.authorize(dto.projectId, user)
    const t = await this.tests.findOne({ where: { id, projectId: dto.projectId } })
    if (!t) throw new NotFoundException('Load test not found')
    if (dto.completedOn !== undefined) {
      if (dto.completedOn !== null && (!validDate(dto.completedOn) || dto.completedOn > siteToday())) {
        throw new BadRequestException('The completion date must be a real date (YYYY-MM-DD), not in the future.')
      }
      t.completedOn = dto.completedOn
    }
    if (dto.location !== undefined) t.location = dto.location?.trim() || null
    if (dto.designLoadT !== undefined) t.designLoadT = dto.designLoadT
    if (dto.maxSettlementMm !== undefined) t.maxSettlementMm = dto.maxSettlementMm
    if (dto.netSettlementMm !== undefined) t.netSettlementMm = dto.netSettlementMm
    if (dto.reboundMm !== undefined) t.reboundMm = dto.reboundMm
    if (dto.stages !== undefined) {
      t.stages = dto.stages.map(s => ({
        label: s.label.trim(), pct: s.pct ?? null, theoreticalT: s.theoreticalT ?? null, actualT: s.actualT ?? null,
        holdMin: s.holdMin ?? null, settlementMm: s.settlementMm ?? null,
      }))
    }
    if (dto.signatures !== undefined) {
      t.signatures = dto.signatures ? { keller: dto.signatures.keller ?? null, kipl: dto.signatures.kipl ?? null, ueed: dto.signatures.ueed ?? null } : null
    }
    if (dto.resultNote !== undefined) t.resultNote = dto.resultNote?.trim() || null
    // What the record now holds decides the status: readings, a date alone, or nothing.
    const readings = t.stages.length > 0 || t.maxSettlementMm != null || t.netSettlementMm != null
    t.status = readings ? 'results' : t.completedOn ? 'no_results' : 'not_recorded'
    t.updatedByName = user.name ?? user.email ?? null
    const saved = await this.tests.save(t)
    this.queueIndex('vsc_test', saved.id, saved.projectId)
    this.queueIndex('vsc_work', saved.workId, saved.projectId)
    return saved
  }
}
