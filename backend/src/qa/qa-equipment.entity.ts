import { Entity, Column } from 'typeorm'
import { BaseEntity } from '../shared/entities/base.entity'

/**
 * Test equipment in the site lab. For now the compression testing machine
 * (kind 'ctm') the cubes are crushed on; its calibrations are QaCalibration.
 */
@Entity('qa_equipment')
export class QaEquipment extends BaseEntity {
  @Column({ name: 'project_id', length: 64 }) projectId: string
  @Column({ length: 20, default: 'ctm' }) kind: string
  @Column({ length: 120 }) name: string
  @Column({ type: 'varchar', length: 120, nullable: true }) make: string | null
  @Column({ type: 'varchar', length: 120, nullable: true }) model: string | null
  @Column({ name: 'serial_no', type: 'varchar', length: 80, nullable: true }) serialNo: string | null
  @Column({ name: 'capacity_kn', type: 'decimal', precision: 8, scale: 1, nullable: true }) capacityKn: number | null
  @Column({ type: 'varchar', length: 160, nullable: true }) location: string | null
  @Column({ default: true }) active: boolean
}

@Entity('qa_calibrations')
export class QaCalibration extends BaseEntity {
  @Column({ name: 'project_id', length: 64 }) projectId: string
  @Column({ name: 'equipment_id', type: 'uuid' }) equipmentId: string
  @Column({ name: 'calibrated_on', type: 'date' }) calibratedOn: string
  /** Inclusive. */
  @Column({ name: 'valid_until', type: 'date' }) validUntil: string
  @Column({ type: 'varchar', length: 160, nullable: true }) agency: string | null
  @Column({ name: 'certificate_no', type: 'varchar', length: 80, nullable: true }) certificateNo: string | null
  @Column({ name: 'certificate_url', type: 'text', nullable: true }) certificateUrl: string | null
  @Column({ type: 'text', nullable: true }) remarks: string | null
  @Column({ name: 'recorded_by_name', type: 'varchar', length: 120, nullable: true }) recordedByName: string | null
}
