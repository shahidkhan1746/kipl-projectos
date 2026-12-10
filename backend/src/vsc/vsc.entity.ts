import { Column, Entity } from 'typeorm'
import { BaseEntity } from '../shared/entities/base.entity'

/** Postgres numerics come back as strings; these read them as numbers (null stays null). */
const num = { to: (v: number | null) => v, from: (v: string | null) => (v == null ? null : Number(v)) }

/** Who a lost day is put down to. 'disputed' when the two sides said different things in writing. */
export type VscParty = 'kipl' | 'keller' | 'neutral' | 'disputed'
export const VSC_PARTIES: VscParty[] = ['kipl', 'keller', 'neutral', 'disputed']

/** Why a day came in low, as the daily report or the group record says. */
export type VscCause = 'stone_supply' | 'keller_plant' | 'load_test' | 'platform' | 'setup' | 'weather' | 'site_issue' | 'other'
export const VSC_CAUSES: VscCause[] = ['stone_supply', 'keller_plant', 'load_test', 'platform', 'setup', 'weather', 'site_issue', 'other']

/** The work package: what was to be built, by whom, and when it ran. */
@Entity('vsc_works')
export class VscWork extends BaseEntity {
  @Column({ name: 'project_id' }) projectId: string
  @Column() name: string
  @Column({ type: 'varchar', nullable: true }) contractor: string | null
  @Column({ name: 'scope_columns', type: 'int' }) scopeColumns: number
  @Column({ name: 'scope_metres', type: 'numeric', nullable: true, transformer: num }) scopeMetres: number | null
  @Column({ name: 'nominal_length_m', type: 'numeric', transformer: num }) nominalLengthM: number
  @Column({ name: 'diameter_mm', type: 'int', nullable: true }) diameterMm: number | null
  @Column({ name: 'cut_off_level', type: 'numeric', nullable: true, transformer: num }) cutOffLevel: number | null
  @Column({ type: 'varchar', nullable: true }) method: string | null
  @Column({ name: 'bucket_m3', type: 'numeric', nullable: true, transformer: num }) bucketM3: number | null
  @Column({ name: 'scope_group_tests', type: 'int' }) scopeGroupTests: number
  @Column({ name: 'scope_single_tests', type: 'int' }) scopeSingleTests: number
  @Column({ name: 'trials_on', type: 'date', nullable: true }) trialsOn: string | null
  @Column({ name: 'started_on', type: 'date', nullable: true }) startedOn: string | null
  @Column({ name: 'completed_on', type: 'date', nullable: true }) completedOn: string | null
  @Column({ name: 'completion_note', type: 'text', nullable: true }) completionNote: string | null
  @Column({ type: 'text', nullable: true }) notes: string | null
}

/** One stone column: where it is, when it was reported done, and what was measured of it. */
@Entity('vsc_columns')
export class VscColumn extends BaseEntity {
  @Column({ name: 'work_id', type: 'uuid' }) workId: string
  @Column({ name: 'project_id' }) projectId: string
  @Column() label: string
  @Column({ name: 'column_no', type: 'int', nullable: true }) columnNo: number | null
  @Column({ name: 'is_trial', default: false }) isTrial: boolean
  @Column({ type: 'numeric', nullable: true, transformer: num }) easting: number | null
  @Column({ type: 'numeric', nullable: true, transformer: num }) northing: number | null
  @Column({ name: 'installed_on', type: 'date', nullable: true }) installedOn: string | null
  @Column({ type: 'varchar', nullable: true }) shift: 'day' | 'night' | null
  /** daily_report (first named in a daily report), signed_sheet, or trial_sheet. */
  @Column({ name: 'date_source', type: 'varchar', nullable: true }) dateSource: string | null
  @Column({ name: 'date_note', type: 'text', nullable: true }) dateNote: string | null
  @Column({ name: 'depth_egl_m', type: 'numeric', nullable: true, transformer: num }) depthEglM: number | null
  /** Length below the cut-off level: the billed length. */
  @Column({ name: 'length_m', type: 'numeric', nullable: true, transformer: num }) lengthM: number | null
  @Column({ name: 'stone_buckets', type: 'numeric', nullable: true, transformer: num }) stoneBuckets: number | null
  @Column({ name: 'stone_m3', type: 'numeric', nullable: true, transformer: num }) stoneM3: number | null
  @Column({ name: 'sheet_ref', type: 'varchar', nullable: true }) sheetRef: string | null
  @Column({ name: 'measured_by_name', type: 'varchar', nullable: true }) measuredByName: string | null
  @Column({ name: 'measured_at', type: 'timestamp', nullable: true }) measuredAt: Date | null
}

/** A contractor's daily report (or a "no VSC work" notice), as written, with what had to be read into it. */
@Entity('vsc_daily_logs')
export class VscDailyLog extends BaseEntity {
  @Column({ name: 'work_id', type: 'uuid' }) workId: string
  @Column({ name: 'project_id' }) projectId: string
  @Column({ name: 'work_date', type: 'date' }) workDate: string
  @Column({ name: 'entry_kind', type: 'varchar' }) entryKind: 'report' | 'notice'
  @Column({ name: 'day_cols', type: 'int' }) dayCols: number
  @Column({ name: 'night_cols', type: 'int' }) nightCols: number
  @Column({ name: 'total_reported', type: 'int', nullable: true }) totalReported: number | null
  @Column({ name: 'metres_reported', type: 'numeric', nullable: true, transformer: num }) metresReported: number | null
  @Column({ name: 'cumulative_reported', type: 'int', nullable: true }) cumulativeReported: number | null
  @Column({ name: 'cumulative_m_reported', type: 'numeric', nullable: true, transformer: num }) cumulativeMReported: number | null
  @Column({ name: 'columns_listed', type: 'int', nullable: true }) columnsListed: number | null
  @Column({ type: 'varchar', nullable: true }) cause: VscCause | null
  @Column({ type: 'varchar', nullable: true }) party: VscParty | null
  @Column({ type: 'text', nullable: true }) remarks: string | null
  @Column({ type: 'jsonb', default: () => "'[]'" }) corrections: string[]
  @Column({ name: 'source_text', type: 'text', nullable: true }) sourceText: string | null
  @Column({ name: 'source_posted_at', type: 'timestamptz', nullable: true }) sourcePostedAt: Date | null
  @Column({ name: 'source_sender', type: 'varchar', nullable: true }) sourceSender: string | null
  @Column({ name: 'updated_by_name', type: 'varchar', nullable: true }) updatedByName: string | null
}

export interface VscLoadStage {
  label: string
  pct: number | null
  theoreticalT: number | null
  actualT: number | null
  holdMin: number | null
  settlementMm: number | null
}

export type VscTestStatus = 'results' | 'no_results' | 'not_recorded'

@Entity('vsc_load_tests')
export class VscLoadTest extends BaseEntity {
  @Column({ name: 'work_id', type: 'uuid' }) workId: string
  @Column({ name: 'project_id' }) projectId: string
  @Column() code: string
  @Column({ type: 'varchar' }) kind: 'group' | 'single'
  @Column({ type: 'int' }) sequence: number
  @Column({ type: 'text', nullable: true }) location: string | null
  @Column({ name: 'point_confirmed_on', type: 'date', nullable: true }) pointConfirmedOn: string | null
  @Column({ name: 'started_at', type: 'timestamptz', nullable: true }) startedAt: Date | null
  @Column({ name: 'completed_on', type: 'date', nullable: true }) completedOn: string | null
  @Column({ name: 'design_load_t', type: 'numeric', nullable: true, transformer: num }) designLoadT: number | null
  @Column({ type: 'jsonb', default: () => "'[]'" }) stages: VscLoadStage[]
  @Column({ name: 'max_settlement_mm', type: 'numeric', nullable: true, transformer: num }) maxSettlementMm: number | null
  @Column({ name: 'net_settlement_mm', type: 'numeric', nullable: true, transformer: num }) netSettlementMm: number | null
  @Column({ name: 'rebound_mm', type: 'numeric', nullable: true, transformer: num }) reboundMm: number | null
  @Column({ type: 'varchar' }) status: VscTestStatus
  @Column({ name: 'result_note', type: 'text', nullable: true }) resultNote: string | null
  /** Whether each party's box on the test sheet is signed; null when the sheet hasn't been seen. */
  @Column({ type: 'jsonb', nullable: true }) signatures: { keller: boolean | null; kipl: boolean | null; ueed: boolean | null } | null
  @Column({ name: 'source_text', type: 'text', nullable: true }) sourceText: string | null
  @Column({ name: 'updated_by_name', type: 'varchar', nullable: true }) updatedByName: string | null
}

export type VscEventStatus = 'open' | 'closed' | 'info'

/** An instruction, notice, incident, visit or milestone, with who raised it and who it is put down to. */
@Entity('vsc_events')
export class VscEvent extends BaseEntity {
  @Column({ name: 'work_id', type: 'uuid' }) workId: string
  @Column({ name: 'project_id' }) projectId: string
  @Column({ name: 'occurred_at', type: 'timestamptz' }) occurredAt: Date
  @Column({ type: 'varchar' }) kind: string
  @Column({ name: 'raised_by', type: 'varchar', nullable: true }) raisedBy: string | null
  @Column({ type: 'varchar', nullable: true }) author: string | null
  @Column() title: string
  @Column({ type: 'text', nullable: true }) detail: string | null
  @Column({ type: 'varchar', nullable: true }) party: VscParty | null
  @Column({ type: 'varchar' }) status: VscEventStatus
  @Column({ name: 'follow_up', type: 'text', nullable: true }) followUp: string | null
  @Column({ name: 'source_text', type: 'text', nullable: true }) sourceText: string | null
  @Column({ name: 'updated_by_name', type: 'varchar', nullable: true }) updatedByName: string | null
}
