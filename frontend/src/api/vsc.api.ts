import api from './client'

export type VscCause = 'stone_supply' | 'keller_plant' | 'load_test' | 'platform' | 'setup' | 'weather' | 'site_issue' | 'other'
export type VscParty = 'kipl' | 'keller' | 'neutral' | 'disputed'
export type VscTestStatus = 'results' | 'no_results' | 'not_recorded'
export type VscEventStatus = 'open' | 'closed' | 'info'

export interface VscWork {
  id: string; projectId: string; name: string; contractor: string | null
  scopeColumns: number; scopeMetres: number | null; nominalLengthM: number; diameterMm: number | null
  cutOffLevel: number | null; method: string | null; bucketM3: number | null
  scopeGroupTests: number; scopeSingleTests: number
  trialsOn: string | null; startedOn: string | null; completedOn: string | null
  completionNote: string | null; notes: string | null
}

export interface VscDay {
  date: string
  kind: 'report' | 'notice' | 'no_report'
  day: number | null; night: number | null; total: number | null
  /** Columns to the end of the day; null inside a stretch nobody reported. */
  cumulative: number | null
  cause: VscCause | null; party: VscParty | null
  unreported: boolean
}

export interface VscSummary {
  scope: { columns: number; metres: number | null; groupTests: number; singleTests: number }
  done: { columns: number; reportedColumns: number; unreportedColumns: number; nominalMetres: number; percent: number; complete: boolean }
  dates: {
    trialsOn: string | null; startedOn: string | null; lastReport: string | null; completedOn: string | null
    calendarDays: number; reports: number; notices: number; workingDays: number; silentDays: string[]
  }
  shifts: { day: number; night: number; nightShare: number | null }
  pace: { average: number | null; typical: number | null; best: { date: string; total: number } | null }
  days: VscDay[]
  unreported: { from: string; to: string; days: number; columns: number; kind: 'gap' | 'after' }[]
  causes: { cause: VscCause; days: number; dates: string[]; columns: number; shortfall: number }[]
  parties: { party: VscParty | 'unassigned'; days: number; shortfall: number }[]
  columns: {
    total: number; dated: number; undated: number; undatedRanges: string[]; flagged: number
    trials: number; trialMetres: number; measured: number; measuredMetres: number; measuredStoneM3: number
  }
  tests: { group: { scope: number; done: number; withResults: number }; single: { scope: number; done: number; withResults: number }; unsigned: string[] }
  anomalies: string[]
  checks: string[]
}

export interface VscDailyLog {
  id: string; workDate: string; entryKind: 'report' | 'notice'
  dayCols: number; nightCols: number; totalReported: number | null; metresReported: number | null
  cumulativeReported: number | null; cumulativeMReported: number | null; columnsListed: number | null
  /** Columns whose date comes from this report (first named here). */
  columnsDated: number
  cause: VscCause | null; party: VscParty | null; remarks: string | null; corrections: string[]
  sourceText: string | null; sourcePostedAt: string | null; sourceSender: string | null; updatedByName: string | null
}

export interface VscStage { label: string; pct: number | null; theoreticalT: number | null; actualT: number | null; holdMin: number | null; settlementMm: number | null }
export interface VscSignatures { keller: boolean | null; kipl: boolean | null; ueed: boolean | null }

export interface VscLoadTest {
  id: string; code: string; kind: 'group' | 'single'; sequence: number; location: string | null
  pointConfirmedOn: string | null; startedAt: string | null; completedOn: string | null; designLoadT: number | null
  stages: VscStage[]; maxSettlementMm: number | null; netSettlementMm: number | null; reboundMm: number | null
  status: VscTestStatus; resultNote: string | null; signatures: VscSignatures | null; sourceText: string | null; updatedByName: string | null
}

export interface VscEvent {
  id: string; occurredAt: string; kind: string; raisedBy: string | null; author: string | null; title: string; detail: string | null
  party: VscParty | null; status: VscEventStatus; followUp: string | null; sourceText: string | null; updatedByName: string | null
}

export interface VscRegister {
  work: VscWork | null
  summary?: VscSummary
  daily?: VscDailyLog[]
  tests?: VscLoadTest[]
  events?: VscEvent[]
}

export interface VscColumn {
  id: string; label: string; columnNo: number | null; isTrial: boolean; easting: number | null; northing: number | null
  installedOn: string | null; shift: 'day' | 'night' | null; dateSource: string | null; dateNote: string | null
  depthEglM: number | null; lengthM: number | null; stoneBuckets: number | null; stoneM3: number | null; sheetRef: string | null
  measuredByName: string | null; measuredAt: string | null
}

export interface MeasurementRow {
  label: string; installedOn?: string | null; shift?: string | null; depthEglM?: number | null; lengthM?: number | null
  stoneBuckets?: number | null; stoneM3?: number | null; sheetRef?: string | null
}
export interface MeasurementResult { dryRun: boolean; ready?: number; updated?: number; errors: { row: number; label: string; message: string }[] }

export interface VscTestWrite {
  projectId: string; completedOn?: string | null; location?: string | null; designLoadT?: number | null
  maxSettlementMm?: number | null; netSettlementMm?: number | null; reboundMm?: number | null
  stages?: VscStage[]; signatures?: VscSignatures | null; resultNote?: string | null
}

export const vscApi = {
  register: (projectId: string) => api.get<VscRegister>('/api/v1/vsc', { params: { projectId } }),
  columns: (projectId: string) => api.get<VscColumn[]>('/api/v1/vsc/columns', { params: { projectId } }),
  measurements: (projectId: string, rows: MeasurementRow[], dryRun: boolean) =>
    api.put<MeasurementResult>('/api/v1/vsc/columns/measurements', { projectId, rows, dryRun }),
  updateDaily: (id: string, data: { projectId: string; cause?: VscCause | null; party?: VscParty | null; remarks?: string | null }) =>
    api.put<VscDailyLog>(`/api/v1/vsc/daily/${id}`, data),
  updateEvent: (id: string, data: { projectId: string; status?: VscEventStatus; party?: VscParty | null; followUp?: string | null }) =>
    api.put<VscEvent>(`/api/v1/vsc/events/${id}`, data),
  updateTest: (id: string, data: VscTestWrite) => api.put<VscLoadTest>(`/api/v1/vsc/tests/${id}`, data),
  reindex: (projectId: string) => api.post<{ queued: boolean }>('/api/v1/vsc/reindex', { projectId }),
}
