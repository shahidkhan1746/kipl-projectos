import { BadRequestException, ForbiddenException, Injectable, NotFoundException, Optional } from '@nestjs/common'
import { InjectRepository } from '@nestjs/typeorm'
import { Between, DataSource, EntityManager, IsNull, Not, Repository } from 'typeorm'
import { ProjectsService } from '../projects/projects.service'
import { Project } from '../projects/project.entity'
import { User, UserRole } from '../users/user.entity'
import { FleetLog } from '../fleet/fleet-log.entity'
import { FuelEntry, FuelMachine, FuelSupplier, FuelSupplierEntry, FuelType } from './fuel.entity'
import { FuelEntryDto, FuelMachineDto, FuelPaymentDto, FuelPaymentReceiptDto, FuelRegisterQueryDto, FuelReportQueryDto, FuelSupplierDto, FuelVoidDto } from './fuel.dto'
import { GENERATOR, MachineInput, matchLogbookName, meterText, normaliseName, readsMinutes, runLedger, summarise } from './fuel-math'
import { pumpAccount } from './pump-math'
import { monthBounds, monthlyReport, shiftMonth } from './fuel-report'
import { renderFuelReportPdf } from './fuel-report-pdf'
import { reportFileName } from './fuel-report-words'
import { StorageService } from '../storage/storage.service'

/** How long a report download link works: long enough to open it, not to pass around. */
export const REPORT_LINK_TTL_SECONDS = 10 * 60

/** What a report download link signs: everything it names, and whom it was made for. */
export const reportLinkKey = (p: { projectId: string; month: string; fuel: string; uid: string }) =>
  `fuel-report|${p.projectId}|${p.month}|${p.fuel}|${p.uid}`

/** Today on site. The server runs in UTC; a fill at 2 a.m. in Srinagar belongs to that day. */
export const siteToday = (now = new Date()) => new Intl.DateTimeFormat('en-CA', { timeZone: 'Asia/Kolkata' }).format(now)

const n = (v: unknown) => (v === null || v === undefined || v === '' ? null : Number(v))
const text = (v: string | null | undefined) => (v?.trim() ? v.trim() : null)

export interface FuelEntryWarning { kind: 'negative_stock' | 'possible_duplicate' | 'meter_backwards'; message: string }

function serialise(e: FuelEntry) {
  return { ...e, litres: Number(e.litres), rate: n(e.rate), amount: n(e.amount), meterReading: n(e.meterReading), supplierId: e.supplierId ?? null }
}
const serialiseSupplier = (s: FuelSupplier) => ({ ...s, rate: n(s.rate) })
const serialisePayment = (e: FuelSupplierEntry) => ({ ...e, amount: Number(e.amount), litres: n(e.litres), rate: n(e.rate) })
const rupees = (v: number) => `Rs ${v.toLocaleString('en-IN', { maximumFractionDigits: 2 })}`
const machineInput = (m: FuelMachine): MachineInput => ({
  id: m.id, name: m.name, ownership: m.ownership, ownerName: m.ownerName, operator: m.operator,
  fuelType: m.fuelType, meterUnit: m.meterUnit, meterMinutes: readsMinutes(m), logbookNames: m.logbookNames, active: m.active,
})
const litresText = (l: number) => `${l.toLocaleString('en-IN', { maximumFractionDigits: 2 })} L`
/**
 * A bill number as compared for duplicates: case and spacing ignored, but its
 * slashes and dashes kept, so "1/23" and "12/3" stay two different bills.
 */
const billKey = (b: string | null | undefined) => (b ?? '').trim().toLowerCase().replace(/\s+/g, ' ')

const ROLE_TITLES: Partial<Record<UserRole, string>> = {
  [UserRole.SUPER_ADMIN]: 'Super Admin',
  [UserRole.ADMIN]: 'Administrator',
  [UserRole.PROJECT_MANAGER]: 'Project Manager',
  [UserRole.ENGINEER]: 'Site Engineer',
  [UserRole.ACCOUNTS]: 'Accounts',
  [UserRole.QA_ENGINEER]: 'QA Engineer',
  [UserRole.SUPERVISOR]: 'Supervisor',
  [UserRole.HR_OFFICER]: 'HR Officer',
  [UserRole.LIAISON_OFFICER]: 'Liaison Officer',
  [UserRole.ACCOUNTANT]: 'Accountant',
  [UserRole.FIELD_STAFF]: 'Field Staff',
  [UserRole.VIEWER]: 'Viewer',
}

export interface ReportSignOff {
  preparedBy: { name: string | null; title: string | null }
  projectManager: { name: string | null; title: string }
}

@Injectable()
export class FuelService {
  constructor(
    @InjectRepository(FuelEntry) private readonly entries: Repository<FuelEntry>,
    @InjectRepository(FuelMachine) private readonly machines: Repository<FuelMachine>,
    @InjectRepository(FleetLog) private readonly fleetLogs: Repository<FleetLog>,
    private readonly projects: ProjectsService,
    @InjectRepository(FuelSupplier) private readonly suppliers: Repository<FuelSupplier>,
    @InjectRepository(FuelSupplierEntry) private readonly supplierEntries: Repository<FuelSupplierEntry>,
    @Optional() private readonly dataSource?: DataSource,
    @Optional() private readonly storage?: StorageService,
  ) {}

  /** Project checks here, not only in the guard: an empty assignment list must fail closed. */
  async authorize(projectId: string, user: User): Promise<Project> {
    if (!projectId || !user?.id) throw new ForbiddenException('An authenticated project context is required')
    const allowed = await this.projects.allowedProjectIds(user)
    if (allowed !== null && !allowed.includes(projectId)) throw new ForbiddenException('Not assigned to this project')
    return this.projects.findById(projectId, user)
  }

  // ─── The register ─────────────────────────────────────────────────────────

  async register(q: FuelRegisterQueryDto, user: User) {
    await this.authorize(q.projectId, user)
    const to = q.to?.slice(0, 10) ?? siteToday()
    const from = q.from?.slice(0, 10) ?? `${to.slice(0, 8)}01`
    if (from > to) throw new BadRequestException('The start date is after the end date')
    const [machines, all, voided, suppliers, supplierEntries] = await Promise.all([
      this.machines.find({ where: { projectId: q.projectId }, order: { active: 'DESC', name: 'ASC' } }),
      this.entries.find({ where: { projectId: q.projectId, voidedAt: IsNull() } }),
      this.entries.find({ where: { projectId: q.projectId, voidedAt: Not(IsNull()), date: Between(from, to) }, order: { voidedAt: 'DESC' } }),
      this.suppliers.find({ where: { projectId: q.projectId }, order: { isDefault: 'DESC', name: 'ASC' } }),
      this.supplierEntries.find({ where: { projectId: q.projectId, voidedAt: IsNull() } }),
    ])
    const inputs = machines.map(machineInput)
    const rows = runLedger(all.map(serialise), inputs)
    const summary = summarise(rows, inputs, from, to, await this.logbookUse(q.projectId, from, to, machines), siteToday())
    // The account with the default supplier, whole history: an advance runs across months.
    const main = suppliers.find(x => x.isDefault && x.active) ?? null
    const pump = main
      ? pumpAccount(
          { id: main.id, name: main.name, rate: n(main.rate) },
          supplierEntries.filter(e => e.supplierId === main.id).map(serialisePayment),
          all.filter(e => e.entryType === 'receipt' && e.fuelType === 'diesel' && e.supplierId === main.id).map(serialise),
          summary.cover.diesel.dailyAverage,
        )
      : null
    return {
      from, to, today: siteToday(), machines: machines.map(m => ({ ...m, meterMinutes: readsMinutes(m) })), suppliers: suppliers.map(serialiseSupplier), pump,
      entries: rows.filter(r => r.entry.date >= from && r.entry.date <= to)
        .map(r => ({ ...r.entry, machineId: r.machineId, balance: r.balance, cost: r.cost, averageRate: r.averageRate })),
      summary,
      voided: voided.map(serialise),
    }
  }

  // ─── The monthly report ───────────────────────────────────────────────────

  /** One month of the register as a report: see fuel-report.ts. */
  async report(q: FuelReportQueryDto, user: User) {
    const project = await this.authorize(q.projectId, user)
    const fuel: FuelType = q.fuel ?? 'diesel'
    const today = siteToday()
    if (`${q.month}-01` > today) throw new BadRequestException('That month has not started yet')
    const { from, to } = monthBounds(q.month)
    const prev = monthBounds(shiftMonth(q.month, -1))
    const [machines, all, suppliers, supplierEntries] = await Promise.all([
      this.machines.find({ where: { projectId: q.projectId }, order: { active: 'DESC', name: 'ASC' } }),
      this.entries.find({ where: { projectId: q.projectId, voidedAt: IsNull() } }),
      this.suppliers.find({ where: { projectId: q.projectId }, order: { isDefault: 'DESC', name: 'ASC' } }),
      this.supplierEntries.find({ where: { projectId: q.projectId, voidedAt: IsNull() } }),
    ])
    const [use, previousUse, signOff] = await Promise.all([
      this.logbookUse(q.projectId, from, to < today ? to : today, machines),
      this.logbookUse(q.projectId, prev.from, prev.to, machines),
      this.resolveSignOff(q.projectId, project, user),
    ])
    const inputs = machines.map(machineInput)
    const entries = all.map(serialise)
    const main = fuel === 'diesel' ? suppliers.find(x => x.isDefault && x.active) ?? null : null
    // Days of cover need the recent rate of issue, which the register's own summary gives.
    const recent = summarise(runLedger(entries, inputs), inputs, today, today, new Map(), today)
    const pump = main
      ? pumpAccount(
          { id: main.id, name: main.name, rate: n(main.rate) },
          supplierEntries.filter(e => e.supplierId === main.id).map(serialisePayment),
          all.filter(e => e.entryType === 'receipt' && e.fuelType === 'diesel' && e.supplierId === main.id).map(serialise),
          recent.cover.diesel.dailyAverage,
        )
      : null
    return {
      ...monthlyReport({
        fuel,
        month: q.month, today, entries, machines: inputs,
        logbookUse: use, previousLogbookUse: previousUse, pump,
        supplierNames: new Map(suppliers.map(x => [x.id, x.name])),
      }),
      signOff,
    }
  }

  /**
   * A link that downloads the month's report as a PDF when opened in a
   * browser: the app hands it to the phone's browser, which saves the file.
   * It works for ten minutes, for the report it names, as the user it was
   * made for.
   */
  async reportLink(q: FuelReportQueryDto, user: User) {
    await this.authorize(q.projectId, user)
    // Refused now, in the app, rather than as an error page in the browser.
    if (`${q.month}-01` > siteToday()) throw new BadRequestException('That month has not started yet')
    if (!this.storage) throw new BadRequestException('Report downloads are not available on this server')
    const fuel: FuelType = q.fuel ?? 'diesel'
    const params = { projectId: q.projectId, month: q.month, fuel, uid: user.id }
    const { url, path, expiresAt } = this.storage.signedDownloadUrl('fuel/report/file', params, reportLinkKey(params), REPORT_LINK_TTL_SECONDS)
    return { url, path, expiresAt, fileName: reportFileName(fuel, q.month) }
  }

  /**
   * The PDF behind a report link. The signature stands in for a session, so
   * the user it was made for is checked again: still active, still in a role
   * that reads the register, still on the project.
   */
  async reportFile(q: FuelReportQueryDto & { uid: string; exp: string; sig: string }, roles: UserRole[]) {
    const fuel: FuelType = q.fuel ?? 'diesel'
    const key = reportLinkKey({ projectId: q.projectId, month: q.month, fuel, uid: q.uid })
    const expired = new ForbiddenException('This download link has expired or is not valid. Download the report again from the app.')
    if (!this.storage?.verifyDownloadUrl(key, Number(q.exp), q.sig)) throw expired
    const user = await this.dataSource?.getRepository(User).findOne({ where: { id: q.uid } })
    if (!user || !user.isActive || !roles.includes(user.role)) throw expired
    const project = await this.authorize(q.projectId, user)
    const report = await this.report({ projectId: q.projectId, month: q.month, fuel }, user)
    const pdf = await renderFuelReportPdf(report, { projectName: project?.name })
    return { pdf, fileName: reportFileName(fuel, q.month) }
  }

  /** Resolves the report preparer and project manager names for the bottom sign-off block. */
  private async resolveSignOff(projectId: string, project: Project | null | undefined, user: User): Promise<ReportSignOff> {
    let preparedTitle = text(user.designation) ?? (user.role ? ROLE_TITLES[user.role] ?? null : null)
    let pmName = text(project?.manager?.name)
    let pmTitle = text(project?.manager?.designation) ?? 'Project Manager'

    if (this.dataSource) {
      if (!text(user.designation) && user.id) {
        try {
          const rows = await this.dataSource.query(
            `SELECT designation FROM employees WHERE user_id = $1 AND status = 'active' LIMIT 1`,
            [user.id],
          )
          const empTitle = text(rows?.[0]?.designation)
          if (empTitle) preparedTitle = empTitle
        } catch { /* fall back to user role label */ }
      }

      if (!pmName) {
        try {
          const empRows = await this.dataSource.query(
            `SELECT e.first_name, e.last_name, e.designation, u.name AS user_name
             FROM employees e
             LEFT JOIN users u ON u.id = e.user_id
             WHERE e.project_id = $1 AND e.status = 'active'
               AND (LOWER(COALESCE(e.designation, '')) LIKE '%project manager%' OR u.role = 'project_manager')
             ORDER BY CASE WHEN u.role = 'project_manager' THEN 0 ELSE 1 END, e.first_name ASC
             LIMIT 2`,
            [projectId],
          )
          if (Array.isArray(empRows) && empRows.length === 1) {
            const r = empRows[0]
            pmName = text(r.user_name) ?? text([r.first_name, r.last_name].filter(Boolean).join(' '))
            pmTitle = text(r.designation) ?? 'Project Manager'
          } else {
            const pmUsers = await this.dataSource.query(
              `SELECT name, designation FROM users WHERE role = 'project_manager' AND is_active = true LIMIT 2`,
            )
            if (Array.isArray(pmUsers) && pmUsers.length === 1) {
              pmName = text(pmUsers[0].name)
              pmTitle = text(pmUsers[0].designation) ?? 'Project Manager'
            } else {
              const teamPm = await this.dataSource.query(
                `SELECT name, title FROM team_members WHERE is_published = true AND LOWER(title) LIKE '%project manager%' ORDER BY sort_order ASC LIMIT 2`,
              )
              if (Array.isArray(teamPm) && teamPm.length === 1) {
                pmName = text(teamPm[0].name)
                pmTitle = text(teamPm[0].title) ?? 'Project Manager'
              }
            }
          }
        } catch { /* leave projectManager.name null when lookup is unavailable */ }
      }
    }

    return {
      preparedBy: { name: text(user.name), title: preparedTitle },
      projectManager: { name: pmName, title: pmTitle },
    }
  }

  /** Hours (plant) or km (vehicles) the Fleet logbook records per machine, matched by the names it goes by. */
  private async logbookUse(projectId: string, from: string, to: string, machines: FuelMachine[]) {
    const use = new Map<string, number>()
    if (!machines.length) return use
    const [plant, vehicles] = await Promise.all([
      this.fleetLogs.createQueryBuilder('f').select('f.machine_id', 'name').addSelect('SUM(f.hours_worked)', 'total')
        .where('f.project_id = :pid AND f.log_type = :t AND f.date BETWEEN :from AND :to', { pid: projectId, t: 'plant', from, to })
        .groupBy('f.machine_id').getRawMany<{ name: string; total: string }>(),
      this.fleetLogs.createQueryBuilder('f').select('f.vehicle', 'name').addSelect('SUM(f.distance_km)', 'total')
        .where('f.project_id = :pid AND f.log_type = :t AND f.date BETWEEN :from AND :to', { pid: projectId, t: 'vehicle', from, to })
        .groupBy('f.vehicle').getRawMany<{ name: string; total: string }>(),
    ])
    const add = (rows: { name: string; total: string }[], unit: 'hours' | 'km') => {
      for (const r of rows) {
        const m = matchLogbookName(r.name, machines.filter(x => x.meterUnit === unit))
        const total = Number(r.total) || 0
        if (m && total > 0) use.set(m.id, Math.round(((use.get(m.id) ?? 0) + total) * 10) / 10)
      }
    }
    add(plant, 'hours'); add(vehicles, 'km')
    return use
  }

  // ─── Entries ──────────────────────────────────────────────────────────────

  async createEntry(dto: FuelEntryDto, user: User) {
    await this.authorize(dto.projectId, user)
    const data = await this.validate(dto)
    const saved = await this.entries.save(this.entries.create({ ...data, recordedById: user.id, recordedByName: user.name ?? null }))
    return { entry: serialise(saved), warnings: await this.warningsFor(saved) }
  }

  async updateEntry(id: string, dto: FuelEntryDto, user: User) {
    await this.authorize(dto.projectId, user)
    const existing = await this.entries.findOne({ where: { id, projectId: dto.projectId } })
    if (!existing) throw new NotFoundException('Fuel entry not found')
    if (existing.voidedAt) throw new BadRequestException('A voided entry cannot be changed')
    if (existing.fleetLogId) throw new BadRequestException('This came from a Fleet logbook entry. Change it there, so the two stay the same.')
    Object.assign(existing, await this.validate(dto))
    const saved = await this.entries.save(existing)
    return { entry: serialise(saved), warnings: await this.warningsFor(saved) }
  }

  async voidEntry(id: string, dto: FuelVoidDto, user: User) {
    await this.authorize(dto.projectId, user)
    const existing = await this.entries.findOne({ where: { id, projectId: dto.projectId } })
    if (!existing) throw new NotFoundException('Fuel entry not found')
    if (existing.voidedAt) throw new BadRequestException('This entry is already voided')
    existing.voidedAt = new Date()
    existing.voidedByName = user.name ?? null
    existing.voidReason = dto.reason.trim()
    return serialise(await this.entries.save(existing))
  }

  private async validate(dto: FuelEntryDto): Promise<Partial<FuelEntry>> {
    const date = dto.date.slice(0, 10)
    if (date > siteToday()) throw new BadRequestException('A fuel entry cannot be dated in the future')
    const litres = Number(dto.litres)
    if (!Number.isFinite(litres) || Math.abs(litres) > 100000) throw new BadRequestException('Enter the litres')
    const base = {
      projectId: dto.projectId, entryType: dto.entryType, date, remarks: text(dto.remarks), photoUrl: text(dto.photoUrl),
      rate: null, amount: null, supplier: null, supplierId: null, billNo: null, machineId: null, operator: null, meterReading: null,
    } as Partial<FuelEntry>

    const fuelType: FuelType = dto.fuelType ?? 'diesel'
    if (dto.entryType === 'adjustment') {
      if (litres === 0) throw new BadRequestException('Enter how many litres the stock is out by')
      if (!base.remarks) throw new BadRequestException('Say why the stock is being adjusted, for example "Opening stock" or "Stock check on 30 Nov"')
      return { ...base, fuelType, litres }
    }
    if (litres <= 0) throw new BadRequestException('Enter the litres')

    if (dto.entryType === 'receipt') {
      const supplier = await this.supplierFor(dto, fuelType)
      let rate = n(dto.rate), amount = n(dto.amount)
      // Bought from the diesel pump with no price given: the pump's current diesel price.
      if (fuelType === 'diesel' && rate === null && amount === null && supplier?.rate) rate = Number(supplier.rate)
      if (rate !== null && amount === null) amount = Math.round(rate * litres * 100) / 100
      if (amount !== null && rate === null) rate = Math.round((amount / litres) * 100) / 100
      return {
        ...base, fuelType, litres, rate, amount,
        supplier: supplier?.name ?? text(dto.supplier), supplierId: supplier?.id ?? null, billNo: text(dto.billNo),
      }
    }

    const machine = dto.machineId ? await this.machines.findOne({ where: { id: dto.machineId, projectId: dto.projectId } }) : null
    if (!machine) throw new BadRequestException('Choose the machine the fuel went into')
    if (!machine.active) throw new BadRequestException(`${machine.name} is marked as no longer on site`)
    // Two decimal places are for hour meters, to keep their minutes; an odometer reads to 0.1 km at most.
    const reading = n(dto.meterReading)
    if (reading !== null && machine.meterUnit === 'km' && Math.abs(reading * 10 - Math.round(reading * 10)) > 1e-6) {
      throw new BadRequestException('An odometer reading takes at most one decimal place')
    }
    return {
      ...base, fuelType: machine.fuelType, litres, machineId: machine.id,
      operator: text(dto.operator) ?? machine.operator, meterReading: n(dto.meterReading),
    }
  }

  /**
   * The supplier a purchase is from. Named on the list by id; or by name; or,
   * when no supplier is given, the default one, since the site buys almost all
   * its diesel from one pump. A supplier typed that is not on the list stays
   * as text and is not paid from any advance.
   */
  private async supplierFor(dto: FuelEntryDto, fuelType: FuelType): Promise<FuelSupplier | null> {
    if (dto.supplierId) {
      const chosen = await this.suppliers.findOne({ where: { id: dto.supplierId, projectId: dto.projectId } })
      if (!chosen) throw new BadRequestException('That supplier is not on this project\'s list')
      return chosen
    }
    const named = text(dto.supplier)
    // Petrol purchases without a named supplier stay cash/free-text rather than drawing down the diesel pump advance.
    if (!named && fuelType !== 'diesel') return null
    const listed = await this.suppliers.find({ where: { projectId: dto.projectId, active: true } })
    if (!named) return listed.find(x => x.isDefault) ?? null
    return listed.find(x => normaliseName(x.name) === normaliseName(named)) ?? null
  }

  /** What a person should know about the entry they just saved. None of these stop the save. */
  private async warningsFor(saved: FuelEntry): Promise<FuelEntryWarning[]> {
    const [all, machines] = await Promise.all([
      this.entries.find({ where: { projectId: saved.projectId, fuelType: saved.fuelType, voidedAt: IsNull() } }),
      this.machines.find({ where: { projectId: saved.projectId } }),
    ])
    const rows = runLedger(all.map(serialise), machines.map(machineInput))
    const warnings: FuelEntryWarning[] = []
    const negative = rows.find(r => r.entry.date >= saved.date && r.balance < 0)
    if (negative) {
      warnings.push({ kind: 'negative_stock', message: `${saved.fuelType === 'petrol' ? 'Petrol' : 'Diesel'} stock goes to ${litresText(negative.balance)} on ${negative.entry.date}. A purchase may not have been entered, or an issue is wrong.` })
    }
    if (saved.entryType === 'receipt') {
      // Two loads in a day are normal (600 L morning and evening); the same
      // load entered twice is not, and would be charged to the pump advance
      // twice. The bill number tells them apart.
      // Only purchases from the same supplier: two pumps can each have a bill 4801.
      const sameSupplier = (o: FuelEntry) => saved.supplierId || o.supplierId
        ? saved.supplierId === o.supplierId
        : normaliseName(saved.supplier) === normaliseName(o.supplier)
      const bill = billKey(saved.billNo)
      const others = rows.map(r => r.entry as FuelEntry).filter(o => o.id !== saved.id && o.entryType === 'receipt' && sameSupplier(o))
      const sameBill = bill ? others.find(o => billKey(o.billNo) === bill) : undefined
      const sameLoad = others.find(o => o.date === saved.date && Number(o.litres) === Number(saved.litres) && (!bill || !billKey(o.billNo)))
      if (sameBill) {
        warnings.push({ kind: 'possible_duplicate', message: `Bill ${saved.billNo!.trim()} is already entered, on ${sameBill.date}. If it is the same purchase, void one of them.` })
      } else if (sameLoad) {
        // The site does not enter bill numbers for now, so a second load the
        // same size is the usual reason for this: say that first.
        warnings.push({ kind: 'possible_duplicate', message: `A purchase of ${litresText(Number(saved.litres))} on ${saved.date} is already recorded. If this is a second load, nothing to do. If it is the same purchase entered twice, void one of them.` })
      }
    }
    if (saved.entryType === 'issue' && saved.machineId) {
      // Two fills the same size on one day are often one fill entered twice;
      // but with two different meter readings they are plainly two fills.
      const reading0 = n(saved.meterReading)
      const same = rows.filter(r => r.entry.id !== saved.id && r.entry.entryType === 'issue' && r.machineId === saved.machineId && r.entry.date === saved.date && Number(r.entry.litres) === Number(saved.litres)
        && !(reading0 !== null && n(r.entry.meterReading) !== null && n(r.entry.meterReading) !== reading0))
      if (same.length) warnings.push({ kind: 'possible_duplicate', message: `${litresText(Number(saved.litres))} for this machine is already recorded on ${saved.date}${same.some(r => r.entry.fleetLogId) ? ' through the Fleet logbook' : ''}. If it is the same fill, void one of them. If it is a second fill, record the meter at each so the two can be told apart.` })
      const reading = n(saved.meterReading)
      if (reading !== null) {
        const mine = rows.filter(r => r.machineId === saved.machineId && r.entry.entryType === 'issue' && n(r.entry.meterReading) !== null)
        const at = mine.findIndex(r => r.entry.id === saved.id)
        const previous = at > 0 ? Number(mine[at - 1].entry.meterReading) : null
        if (previous !== null && reading < previous) {
          const m = machines.find(x => x.id === saved.machineId)
          const unit = m?.meterUnit ?? 'hours', minutes = m ? readsMinutes(m) : false
          warnings.push({ kind: 'meter_backwards', message: `The meter reading ${meterText(reading, unit, minutes)} is lower than the last one, ${meterText(previous, unit, minutes)}. Check the reading, or note it if the meter was changed.` })
        }
      }
    }
    return warnings
  }

  // ─── The pump account ─────────────────────────────────────────────────────

  /** Money paid to the filling station. Says so if it looks like one already entered. */
  async createPayment(dto: FuelPaymentDto, user: User) {
    await this.authorize(dto.projectId, user)
    const supplier = dto.supplierId
      ? await this.suppliers.findOne({ where: { id: dto.supplierId, projectId: dto.projectId } })
      : await this.suppliers.findOne({ where: { projectId: dto.projectId, isDefault: true, active: true } })
    if (!supplier) throw new BadRequestException('There is no filling station on this project\'s list to pay')
    const date = dto.date.slice(0, 10)
    if (date > siteToday()) throw new BadRequestException('A payment cannot be dated in the future')
    const amount = Math.round(Number(dto.amount) * 100) / 100
    if (!Number.isFinite(amount) || amount <= 0) throw new BadRequestException('Enter the amount paid')
    const reference = text(dto.reference)
    // The same form sent again (its reply was lost on the way back): answer with
    // the payment already saved rather than saving it a second time.
    const requestKey = text(dto.requestKey)
    const replay = async () => requestKey ? this.supplierEntries.findOne({ where: { projectId: dto.projectId, requestKey } }) : null
    const already = await replay()
    if (already) return { entry: serialisePayment(already), warnings: [] }
    const earlier = await this.supplierEntries.find({ where: { projectId: dto.projectId, supplierId: supplier.id, entryType: 'payment', voidedAt: IsNull() } })
    let saved: FuelSupplierEntry
    try {
      saved = await this.supplierEntries.save(this.supplierEntries.create({
        projectId: dto.projectId, supplierId: supplier.id, entryType: 'payment', date, amount,
        litres: null, rate: null, mode: dto.mode ?? null, reference, remarks: text(dto.remarks),
        receiptUrl: text(dto.receiptUrl), requestKey, recordedById: user.id, recordedByName: user.name ?? null,
      }))
    } catch (error) {
      // Two copies racing: the other one won, and it is the same payment.
      const won = await replay()
      if (won) return { entry: serialisePayment(won), warnings: [] }
      throw error
    }
    const warnings: { kind: 'possible_duplicate'; message: string }[] = []
    const same = earlier.find(e => (reference && normaliseName(e.reference) === normaliseName(reference)) || (e.date === date && Number(e.amount) === amount))
    if (same) {
      warnings.push({ kind: 'possible_duplicate', message: `A payment of ${rupees(Number(same.amount))} on ${same.date}${same.reference ? ` (ref ${same.reference})` : ''} is already recorded. If it is the same payment, void one of them.` })
    }
    return { entry: serialisePayment(saved), warnings }
  }

  /** Attach (or replace) the receipt of a payment already recorded. */
  async attachReceipt(id: string, dto: FuelPaymentReceiptDto, user: User) {
    await this.authorize(dto.projectId, user)
    const existing = await this.supplierEntries.findOne({ where: { id, projectId: dto.projectId, entryType: 'payment' } })
    if (!existing) throw new NotFoundException('Payment not found')
    if (existing.voidedAt) throw new BadRequestException('This payment is voided')
    // Only the receipt column, and only while the payment is still live: a
    // void saved meanwhile is never overwritten by this.
    const result = await this.supplierEntries.update({ id, projectId: dto.projectId, entryType: 'payment', voidedAt: IsNull() }, { receiptUrl: dto.receiptUrl.trim() })
    if (!result.affected) throw new BadRequestException('This payment is voided')
    return serialisePayment((await this.supplierEntries.findOne({ where: { id } }))!)
  }

  async voidPayment(id: string, dto: FuelVoidDto, user: User) {
    await this.authorize(dto.projectId, user)
    const existing = await this.supplierEntries.findOne({ where: { id, projectId: dto.projectId } })
    if (!existing) throw new NotFoundException('Payment not found')
    if (existing.voidedAt) throw new BadRequestException('This is already voided')
    existing.voidedAt = new Date()
    existing.voidedByName = user.name ?? null
    existing.voidReason = dto.reason.trim()
    return serialisePayment(await this.supplierEntries.save(existing))
  }

  /** Add a supplier, or change its name, its current price, or which one is the default. */
  async saveSupplier(id: string | null, dto: FuelSupplierDto, user: User) {
    await this.authorize(dto.projectId, user)
    const existing = id ? await this.suppliers.findOne({ where: { id, projectId: dto.projectId } }) : null
    if (id && !existing) throw new NotFoundException('Supplier not found')
    const name = dto.name.trim()
    const others = await this.suppliers.find({ where: { projectId: dto.projectId } })
    if (others.some(x => x.id !== id && normaliseName(x.name) === normaliseName(name))) throw new BadRequestException(`${name} is already on the list`)
    const makeDefault = dto.isDefault ?? existing?.isDefault ?? !others.some(x => x.isDefault)
    if (makeDefault) {
      for (const other of others.filter(x => x.id !== id && x.isDefault)) await this.suppliers.save(Object.assign(other, { isDefault: false }))
    }
    const data = { projectId: dto.projectId, name, rate: n(dto.rate), isDefault: makeDefault, active: dto.active ?? existing?.active ?? true }
    return serialiseSupplier(await this.suppliers.save(existing ? Object.assign(existing, data) : this.suppliers.create(data)))
  }

  // ─── Machines ─────────────────────────────────────────────────────────────

  async createMachine(dto: FuelMachineDto, user: User) {
    await this.authorize(dto.projectId, user)
    return this.machines.save(this.machines.create(await this.machineData(dto, null)))
  }

  async updateMachine(id: string, dto: FuelMachineDto, user: User) {
    await this.authorize(dto.projectId, user)
    const existing = await this.machines.findOne({ where: { id, projectId: dto.projectId } })
    if (!existing) throw new NotFoundException('Machine not found')
    Object.assign(existing, await this.machineData(dto, id))
    return this.machines.save(existing)
  }

  private async machineData(dto: FuelMachineDto, id: string | null): Promise<Partial<FuelMachine>> {
    const name = dto.name.trim()
    const others = await this.machines.find({ where: { projectId: dto.projectId } })
    if (others.some(m => m.id !== id && normaliseName(m.name) === normaliseName(name))) throw new BadRequestException(`${name} is already on the list`)
    if (dto.assetId) {
      const found = await this.machines.query('SELECT 1 FROM office_assets WHERE id = $1 AND project_id = $2', [dto.assetId, dto.projectId])
      if (!found.length) throw new BadRequestException('That asset is not in this project\'s register')
    }
    const owned = dto.ownership === 'owned'
    // Hours and minutes is for an hour meter only. Not sent (an older screen):
    // a new machine follows its name, so a DG set or generator reads hours and
    // minutes and an excavator decimal hours; an existing one is left alone,
    // the column not written at all, so a choice made meanwhile is not undone.
    const meterMinutes = dto.meterUnit !== 'hours' ? false
      : dto.meterMinutes !== undefined ? dto.meterMinutes
        : id ? undefined : GENERATOR.test(`${name} ${dto.kind ?? ''}`)
    return {
      projectId: dto.projectId, name, kind: text(dto.kind), ownership: dto.ownership,
      ownerName: owned ? null : text(dto.ownerName), assetId: owned ? dto.assetId ?? null : null,
      operator: text(dto.operator), fuelType: dto.fuelType, meterUnit: dto.meterUnit, ...(meterMinutes === undefined ? {} : { meterMinutes }),
      logbookNames: text(dto.logbookNames), active: dto.active ?? true,
    }
  }

  // ─── The Fleet logbook's "Diesel issued" ──────────────────────────────────

  /**
   * Diesel typed into a Fleet logbook entry is an issue from the store, so it
   * is kept as one: the same record, moved with the logbook entry, never a
   * second copy to fall out of step.
   *
   * Logbook entries dated before the register's first entry for the project
   * are left alone: they predate the stock count, and pulling them in would
   * take stock below zero.
   */
  async syncFromFleetLog(log: FleetLog, manager?: EntityManager) {
    const entries = manager ? manager.getRepository(FuelEntry) : this.entries
    const machines = manager ? manager.getRepository(FuelMachine) : this.machines
    const litres = Number(log.fuelLitres) || 0
    const linked = await entries.findOne({ where: { fleetLogId: log.id } })
    if (linked?.voidedAt) return null // voided on purpose in the register; do not bring it back
    if (litres <= 0) {
      if (linked) await entries.save(Object.assign(linked, { voidedAt: new Date(), voidedByName: log.reportedBy ?? null, voidReason: 'Diesel taken off the Fleet logbook entry' }))
      return null
    }
    const name = log.logType === 'plant' ? log.machineId : log.vehicle
    const machine = matchLogbookName(name, await machines.find({ where: { projectId: log.projectId } }))
    const fuelType: FuelType = machine?.fuelType ?? 'diesel'
    if (!linked) {
      const first = await entries.findOne({ where: { projectId: log.projectId, fuelType, voidedAt: IsNull() }, order: { date: 'ASC' } })
      if (!first || log.date < first.date) return null
    }
    const meter = log.logType === 'plant' ? n(log.hourStart) : n(log.meterStart)
    const data: Partial<FuelEntry> = {
      projectId: log.projectId, entryType: 'issue', fuelType, date: log.date, litres,
      machineId: machine?.id ?? null, logbookMachine: text(name), operator: text(log.operator ?? log.driver) ?? machine?.operator ?? null,
      meterReading: meter, fleetLogId: log.id, remarks: 'Recorded through the Fleet logbook',
    }
    if (linked) return entries.save(Object.assign(linked, data))
    return entries.save(entries.create({ ...data, recordedByName: log.reportedBy ?? null }))
  }

  async voidForFleetLog(fleetLogId: string, manager?: EntityManager) {
    const entries = manager ? manager.getRepository(FuelEntry) : this.entries
    const linked = await entries.findOne({ where: { fleetLogId } })
    if (!linked || linked.voidedAt) return
    await entries.save(Object.assign(linked, { voidedAt: new Date(), voidReason: 'The Fleet logbook entry was deleted' }))
  }
}
