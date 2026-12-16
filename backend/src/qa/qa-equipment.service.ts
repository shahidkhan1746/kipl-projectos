import { BadRequestException, Injectable, NotFoundException, Optional } from '@nestjs/common'
import { InjectRepository } from '@nestjs/typeorm'
import { EventEmitter2 } from '@nestjs/event-emitter'
import { Repository } from 'typeorm'
import { QaCalibration, QaEquipment } from './qa-equipment.entity'
import { calibrationNow, defaultValidUntil, type Calibration } from './ctm-calibration'

const text = (v: unknown, max: number): string | null => {
  if (typeof v !== 'string') return null
  const t = v.trim()
  return t ? t.slice(0, max) : null
}
const isoDate = (v: unknown): string | null => (typeof v === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(v.trim()) ? v.trim() : null)
/** Web links only: an upload's URL, never a data: or javascript: string. */
const link = (v: unknown): string | null => (typeof v === 'string' && /^https?:\/\/\S+$/i.test(v.trim()) && v.length <= 2048 ? v.trim() : null)
const decimalOrNull = (v: unknown): number | null => {
  if (v === null || v === undefined || v === '') return null
  const n = Number(v)
  if (!Number.isFinite(n) || n <= 0) throw new BadRequestException(`"${String(v)}" is not a capacity in kN`)
  return n
}

export function toCalibration(c: QaCalibration): Calibration {
  return {
    id: c.id, calibratedOn: String(c.calibratedOn).slice(0, 10), validUntil: String(c.validUntil).slice(0, 10),
    agency: c.agency, certificateNo: c.certificateNo, certificateUrl: c.certificateUrl, remarks: c.remarks,
  }
}

/**
 * The site lab's compression testing machine and its calibrations. The site
 * has one CTM; the first active one is the machine every break is checked
 * against.
 */
@Injectable()
export class QaEquipmentService {
  constructor(
    @InjectRepository(QaEquipment) private readonly equipment: Repository<QaEquipment>,
    @InjectRepository(QaCalibration) private readonly calibrations: Repository<QaCalibration>,
    @Optional() private readonly events?: EventEmitter2,
  ) {}

  async list(projectId: string, today = new Date().toISOString().slice(0, 10)) {
    if (!projectId) throw new BadRequestException('Project ID is required')
    const machines = await this.equipment.find({ where: { projectId }, order: { active: 'DESC', createdAt: 'ASC' } })
    const cals = machines.length ? await this.calibrations.find({ where: { projectId }, order: { calibratedOn: 'DESC' } }) : []
    return machines.map(m => {
      const own = cals.filter(c => c.equipmentId === m.id)
      return { ...m, calibrations: own.map(c => ({ ...toCalibration(c), recordedByName: c.recordedByName, createdAt: c.createdAt })), now: calibrationNow(own.map(toCalibration), today) }
    })
  }

  /** The calibrations of the site CTM: the first active one. Empty with none recorded. */
  async siteCtmCalibrations(projectId: string): Promise<{ equipment: QaEquipment | null; calibrations: Calibration[] }> {
    const ctm = await this.equipment.findOne({ where: { projectId, kind: 'ctm', active: true }, order: { createdAt: 'ASC' } })
    if (!ctm) return { equipment: null, calibrations: [] }
    const cals = await this.calibrations.find({ where: { equipmentId: ctm.id } })
    return { equipment: ctm, calibrations: cals.map(toCalibration) }
  }

  async create(dto: Record<string, unknown>) {
    const projectId = text(dto.projectId, 64)
    if (!projectId) throw new BadRequestException('Project ID is required')
    const name = text(dto.name, 120) ?? 'Compression testing machine'
    const saved = await this.equipment.save(this.equipment.create({
      projectId, kind: 'ctm', name,
      make: text(dto.make, 120), model: text(dto.model, 120), serialNo: text(dto.serialNo, 80),
      capacityKn: decimalOrNull(dto.capacityKn), location: text(dto.location, 160), active: true,
    }))
    this.changed(saved.id, projectId)
    return saved
  }

  async update(id: string, dto: Record<string, unknown>) {
    const m = await this.equipment.findOne({ where: { id } })
    if (!m) throw new NotFoundException('That machine is not in the lab register')
    if (dto.name !== undefined) m.name = text(dto.name, 120) ?? m.name
    if (dto.make !== undefined) m.make = text(dto.make, 120)
    if (dto.model !== undefined) m.model = text(dto.model, 120)
    if (dto.serialNo !== undefined) m.serialNo = text(dto.serialNo, 80)
    if (dto.capacityKn !== undefined) m.capacityKn = decimalOrNull(dto.capacityKn)
    if (dto.location !== undefined) m.location = text(dto.location, 160)
    if (dto.active !== undefined) m.active = Boolean(dto.active)
    const saved = await this.equipment.save(m)
    this.changed(saved.id, saved.projectId)
    return saved
  }

  async addCalibration(equipmentId: string, dto: Record<string, unknown>, recordedByName?: string) {
    const m = await this.equipment.findOne({ where: { id: equipmentId } })
    if (!m) throw new NotFoundException('That machine is not in the lab register')
    const calibratedOn = isoDate(dto.calibratedOn)
    if (!calibratedOn) throw new BadRequestException('The date of calibration is required')
    const today = new Date().toISOString().slice(0, 10)
    if (calibratedOn > today) throw new BadRequestException('A calibration cannot be dated after today')
    const validUntil = isoDate(dto.validUntil) ?? defaultValidUntil(calibratedOn)
    if (validUntil < calibratedOn) throw new BadRequestException('"Valid until" falls before the calibration')
    if (dto.certificateUrl && !link(dto.certificateUrl)) throw new BadRequestException('The certificate must be an uploaded file')
    const saved = await this.calibrations.save(this.calibrations.create({
      projectId: m.projectId, equipmentId: m.id, calibratedOn, validUntil,
      agency: text(dto.agency, 160), certificateNo: text(dto.certificateNo, 80), certificateUrl: link(dto.certificateUrl),
      remarks: text(dto.remarks, 2000), recordedByName: text(recordedByName, 120),
    }))
    this.changed(m.id, m.projectId)
    return toCalibration(saved)
  }

  async removeCalibration(id: string) {
    const c = await this.calibrations.findOne({ where: { id } })
    if (!c) throw new NotFoundException('That calibration is not recorded')
    await this.calibrations.delete(id)
    this.changed(c.equipmentId, c.projectId)
    return { ok: true }
  }

  /** Re-index the machine in the AI vault: its calibrations are part of it. */
  private changed(id: string, projectId: string) {
    this.events?.emit('kb.entity.changed', { type: 'qa_equipment', id, projectId })
  }
}
