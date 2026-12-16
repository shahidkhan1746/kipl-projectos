import { Entity, Column, Index } from 'typeorm'
import { BaseEntity } from '../shared/entities/base.entity'

@Entity('qa_cube_tests')
// The book's S.No, once per project (2026-12-16a-qa-cube-register.sql); sets
// without one are not constrained.
@Index('uq_qa_cube_tests_register_no', ['projectId', 'registerNo'], { unique: true, where: '"register_no" IS NOT NULL' })
export class CubeTest extends BaseEntity {
  @Column({ name: 'project_id', length: 64 })
  projectId: string

  @Column({ name: 'sample_code', length: 64 })
  sampleCode: string

  @Column({ name: 'pour_location', length: 255 })
  pourLocation: string

  @Column({ name: 'structure_element', length: 128 })
  structureElement: string

  @Column({ length: 32 })
  grade: string // M15, M20, M25, M30, M35, M40, M50

  @Column({ name: 'cement_type', length: 32, default: 'OPC_53' })
  cementType: string

  @Column({ name: 'cast_date', type: 'date' })
  castDate: string

  @Column({ name: 'batch_or_mix_id', length: 128, nullable: true })
  batchOrMixId?: string

  @Column({ name: 'curing_method', length: 64, default: 'Water Curing' })
  curingMethod: string

  @Column({ name: 'curing_temp_celsius', type: 'decimal', precision: 5, scale: 2, default: 20.0 })
  curingTempCelsius: number

  @Column({ name: 'fck_required_mpa', type: 'decimal', precision: 6, scale: 2 })
  fckRequiredMpa: number

  // ── Pour record ──
  // The cube form has always asked for these. Until the 2026-09-24 migration
  // there was nowhere to put them, so every one was discarded on save.
  @Column({ name: 'cement_brand', length: 64, nullable: true })
  cementBrand?: string

  @Column({ name: 'water_cement_ratio', type: 'decimal', precision: 4, scale: 2, nullable: true })
  waterCementRatio?: number

  @Column({ name: 'slump_mm', type: 'decimal', precision: 6, scale: 2, nullable: true })
  slumpMm?: number

  @Column({ name: 'cube_count', type: 'int', default: 6 })
  cubeCount: number

  @Column({ name: 'mix_type', length: 32, default: 'design' })
  mixType: string

  /** The handwritten register's S.No for this set; one per set within a project. */
  @Column({ name: 'register_no', type: 'int', nullable: true })
  registerNo?: number | null

  // ── Register: cube weights (grams, as the book writes them) and signatures ──
  // Density is weight / 3375 cm³ (a 150 mm cube); see cube-register.ts.
  @Column({ name: 'weight_7d_1_g', type: 'decimal', precision: 8, scale: 1, nullable: true })
  weight7d1G?: number | null

  @Column({ name: 'weight_7d_2_g', type: 'decimal', precision: 8, scale: 1, nullable: true })
  weight7d2G?: number | null

  @Column({ name: 'weight_7d_3_g', type: 'decimal', precision: 8, scale: 1, nullable: true })
  weight7d3G?: number | null

  @Column({ name: 'weight_28d_1_g', type: 'decimal', precision: 8, scale: 1, nullable: true })
  weight28d1G?: number | null

  @Column({ name: 'weight_28d_2_g', type: 'decimal', precision: 8, scale: 1, nullable: true })
  weight28d2G?: number | null

  @Column({ name: 'weight_28d_3_g', type: 'decimal', precision: 8, scale: 1, nullable: true })
  weight28d3G?: number | null

  /** KIPL's and UEED's signatures against each day's line in the register. */
  @Column({ name: 'signed_kipl_7d', type: 'boolean', default: false })
  signedKipl7d: boolean

  @Column({ name: 'signed_ueed_7d', type: 'boolean', default: false })
  signedUeed7d: boolean

  @Column({ name: 'signed_kipl_28d', type: 'boolean', default: false })
  signedKipl28d: boolean

  @Column({ name: 'signed_ueed_28d', type: 'boolean', default: false })
  signedUeed28d: boolean

  // ── 7-Day Test Record ──
  @Column({ name: 'test_7d_date', type: 'date', nullable: true })
  test7dDate?: string

  @Column({ name: 'load_7d_1_kn', type: 'decimal', precision: 8, scale: 2, nullable: true })
  load7d1Kn?: number

  @Column({ name: 'load_7d_2_kn', type: 'decimal', precision: 8, scale: 2, nullable: true })
  load7d2Kn?: number

  @Column({ name: 'load_7d_3_kn', type: 'decimal', precision: 8, scale: 2, nullable: true })
  load7d3Kn?: number

  @Column({ name: 'avg_strength_7d_mpa', type: 'decimal', precision: 6, scale: 2, nullable: true })
  avgStrength7dMpa?: number

  @Column({ name: 'predicted_28d_mpa', type: 'decimal', precision: 6, scale: 2, nullable: true })
  predicted28dMpa?: number

  /** When the cube was actually crushed. test7dDate is when it was due. */
  @Column({ name: 'break_7d_date', type: 'date', nullable: true })
  break7dDate?: string

  @Column({ name: 'status_7d', length: 32, default: 'PENDING' })
  status7d: string // PENDING, ON_TRACK, AT_RISK, FAILED

  // ── 28-Day Test Record ──
  @Column({ name: 'test_28d_date', type: 'date', nullable: true })
  test28dDate?: string

  @Column({ name: 'load_28d_1_kn', type: 'decimal', precision: 8, scale: 2, nullable: true })
  load28d1Kn?: number

  @Column({ name: 'load_28d_2_kn', type: 'decimal', precision: 8, scale: 2, nullable: true })
  load28d2Kn?: number

  @Column({ name: 'load_28d_3_kn', type: 'decimal', precision: 8, scale: 2, nullable: true })
  load28d3Kn?: number

  @Column({ name: 'avg_strength_28d_mpa', type: 'decimal', precision: 6, scale: 2, nullable: true })
  avgStrength28dMpa?: number

  /** When the cube was actually crushed. test28dDate is when it was due. */
  @Column({ name: 'break_28d_date', type: 'date', nullable: true })
  break28dDate?: string

  @Column({ name: 'status_28d', length: 32, default: 'PENDING' })
  status28d: string // PENDING, PASSED, FAILED

  @Column({ name: 'overall_status', length: 32, default: 'CAST' })
  overallStatus: string // CAST, 7D_TESTED, COMPLETED_PASSED, COMPLETED_FAILED

  @Column({ name: 'technician_name', length: 128, nullable: true })
  technicianName?: string

  @Column({ type: 'text', nullable: true })
  remarks?: string
}
