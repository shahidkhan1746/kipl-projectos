import api from './client'

export type FuelType = 'diesel' | 'petrol'
export type FuelEntryType = 'receipt' | 'issue' | 'adjustment'
export type MeterUnit = 'hours' | 'km'
/** owned: the company's. hired: a hire firm's. staff: a staff member's own vehicle, given diesel as an allowance. */
export type Ownership = 'owned' | 'hired' | 'staff'

export interface FuelMachine {
  id: string; projectId: string; name: string; kind: string | null
  /** ownerName: the hire firm (hired) or the staff member (staff). */
  ownership: Ownership; ownerName: string | null; assetId: string | null
  operator: string | null; fuelType: FuelType; meterUnit: MeterUnit
  /**
   * An hour meter that reads hours and minutes, like the DG panel; other hour
   * meters read decimal hours (7644.5). Missing from the previous server:
   * then the name decides (see meterKind).
   */
  meterMinutes?: boolean | null
  /** Names the Fleet logbook uses for it, comma-separated. */
  logbookNames: string | null
  active: boolean
}

export interface FuelEntry {
  id: string; projectId: string; entryType: FuelEntryType; fuelType: FuelType; date: string
  litres: number; rate: number | null; amount: number | null; supplier: string | null; billNo: string | null
  machineId: string | null; operator: string | null; meterReading: number | null
  logbookMachine: string | null; fleetLogId: string | null
  remarks: string | null; photoUrl: string | null; recordedByName: string | null; createdAt: string
  voidedAt: string | null; voidedByName: string | null; voidReason: string | null
  /** Purchases: the supplier on the list whose advance pays for it. */
  supplierId: string | null
}

/** Where the site buys fuel. The default one is assumed for a purchase naming none, at its current rate. */
export interface FuelSupplier {
  id: string; projectId: string; name: string
  /** Diesel, per litre. */
  rate: number | null
  /** Petrol, per litre: a petrol purchase is never priced at the diesel rate. */
  petrolRate?: number | null
  isDefault: boolean; active: boolean
}

export const PAYMENT_MODES = ['NEFT', 'RTGS', 'IMPS', 'UPI', 'Cheque', 'Cash'] as const
export type PaymentMode = (typeof PAYMENT_MODES)[number]

/**
 * One line of the pump account. payment: money paid in. lift: diesel taken
 * that is not in the stock register (before it began). purchase: a register
 * purchase paid from the advance.
 */
export interface PumpLine {
  id: string; kind: 'payment' | 'lift' | 'purchase'; date: string
  /** The fuel a purchase was; null for payments and lifts. */
  fuelType?: FuelType | null
  amount: number; estimated: boolean; litres: number | null; rate: number | null
  mode: string | null; reference: string | null; remarks: string | null; recordedByName: string | null
  /** The paper behind the line: a payment's bank receipt, a purchase's slip photo. */
  receiptUrl?: string | null
  /** Advance left after this line; negative when the pump is giving credit. */
  balance: number
}

export interface PumpAccount {
  supplier: { id: string; name: string; rate: number | null }
  paid: number; taken: number; litresTaken: number; balance: number
  balanceLitres: number | null; daysCovered: number | null
  warning: 'overdrawn' | 'low' | null
  lastPayment: { date: string; amount: number; mode: string | null; reference: string | null } | null
  lines: PumpLine[]
}

/** A register line: the entry with the stock after it and, for issues, its cost at the average rate. */
export interface FuelRow extends FuelEntry { balance: number; cost: number | null; averageRate: number | null }

export interface MachineUse {
  machineId: string; name: string; ownership: Ownership; ownerName: string | null; operator: string | null
  fuelType: FuelType; meterUnit: MeterUnit; meterMinutes?: boolean
  litres: number; cost: number | null; fills: number; fillsWithoutMeter: number
  lastMeter: number | null; lastFillDate: string | null
  meterRate: number | null; logbookUse: number | null; logbookRate: number | null
  /** Odometer vehicles: mileage in km per litre, from the odometer at fills or else the logbook's km. Null for plant. */
  kmPerLitre: number | null; logbookKmPerLitre: number | null
}

export type FuelWarning =
  | { kind: 'negative_stock'; fuelType: FuelType; date: string; balance: number }
  | { kind: 'meter_backwards'; machineId: string; name: string; date: string; reading: number; previous: number; meterUnit?: MeterUnit; meterMinutes?: boolean }
  | { kind: 'no_meter'; machines: { machineId: string; name: string; fills: number }[] }
  | { kind: 'unlisted_machine'; logbookMachine: string; litres: number }
  | { kind: 'unpriced_receipts'; fuelType: FuelType; count: number; litres: number }

export interface FuelSummary {
  stock: Record<FuelType, { opening: number; closing: number; now: number }>
  totals: Record<FuelType, { received: number; receivedAmount: number; issued: number; issuedCost: number; issuedPricedLitres: number; adjusted: number }>
  machines: MachineUse[]
  /** By firm and fuel; older servers send no fuelType (diesel). */
  hiredOwners: { ownerName: string; fuelType?: FuelType; litres: number; cost: number | null; machines: string[] }[]
  /** Diesel given to staff for their own vehicles, by person. Out of stock like any issue; not machine work. */
  staff: { person: string; fuelType?: FuelType; litres: number; fills: number; cost: number | null; vehicles: string[] }[]
  warnings: FuelWarning[]
  /** Litres issued per day recently (up to 14 days), and how many days the stock lasts at that rate. */
  cover: Record<FuelType, { dailyAverage: number | null; daysOfCover: number | null; windowDays: number }>
}

export interface FuelRegister {
  from: string; to: string; today: string
  machines: FuelMachine[]
  entries: FuelRow[]
  summary: FuelSummary
  voided: FuelEntry[]
  suppliers: FuelSupplier[]
  /** The account with the default supplier, all time. Null until one is listed. */
  pump: PumpAccount | null
}

export interface FuelEntryWrite {
  projectId: string; entryType: FuelEntryType; date: string; litres: number
  fuelType?: FuelType; rate?: number | null; amount?: number | null; supplier?: string | null; supplierId?: string | null; billNo?: string | null
  machineId?: string | null; operator?: string | null; meterReading?: number | null; remarks?: string | null
}
export type FuelMachineWrite = Omit<FuelMachine, 'id' | 'assetId'> & { assetId?: string | null }
export interface SavedFuelEntry { entry: FuelEntry; warnings: { kind: string; message: string }[] }
export interface FuelPaymentWrite { projectId: string; supplierId?: string | null; date: string; amount: number; mode?: PaymentMode | null; reference?: string | null; remarks?: string | null; receiptUrl?: string | null; requestKey?: string | null }
export interface FuelSupplierWrite { projectId: string; name: string; rate?: number | null; petrolRate?: number | null; isDefault?: boolean; active?: boolean }

/** One month of the register as a report: backend/src/fuel/fuel-report.ts. */
export interface MonthTotals {
  month: string; received: number; receivedAmount: number; issued: number; issuedCost: number
  /** Rupees per litre paid that month, weighted by litres. */
  averageRate: number | null
}

export interface ReportMachine {
  machineId: string; name: string; ownership: Ownership; ownerName: string | null; meterUnit: MeterUnit
  litres: number; cost: number | null
  /** Share of the month's issued value, 0 to 1. */
  share: number | null
  /** L/hr for plant, km/L for vehicles. */
  rate: number | null; unit: 'L/hr' | 'km/L'; previousRate: number | null
  /** Positive is worse than last month: more L/hr, or fewer km/L. */
  worseBy: number | null
  /** Rupees per hour worked or per km driven. */
  costPerUnit: number | null
  use: number | null
  flag: 'worse_than_usual' | null
}

export interface MonthlyReport {
  /** Which register: every figure is of this fuel. Older servers send none: diesel. */
  fuel?: FuelType
  month: string; from: string; to: string; previousMonth: string; inProgress: boolean; generatedOn: string
  summary: FuelSummary
  /** Last month; for a month in progress, only its same days (1 to previousTo). */
  previous: MonthTotals
  previousTo: string
  trend: MonthTotals[]
  daily: { date: string; received: number; issued: number; balance: number }[]
  purchases: { id: string; date: string; litres: number; rate: number | null; amount: number | null; billNo: string | null; supplier: string | null }[]
  rates: { average: number; min: number; max: number; first: number; last: number } | null
  machines: ReportMachine[]
  /** firmsTotal: to deduct from hire bills. staffTotal: allowances, not recovered. */
  recoverable: { firms: FuelSummary['hiredOwners']; staff: FuelSummary['staff']; firmsTotal: number | null; staffTotal: number | null }
  pump: {
    supplier: string; opening: number; paid: number; payments: number; taken: number; litresTaken: number; closing: number
    lines: PumpLine[]; daysCovered: number | null; balanceLitres: number | null
  } | null
}

export const fuelApi = {
  register: (projectId: string, from: string, to: string) => api.get<FuelRegister>('/api/v1/fuel', { params: { projectId, from, to } }),
  report: (projectId: string, month: string, fuel: FuelType = 'diesel') => api.get<MonthlyReport>('/api/v1/fuel/report', { params: { projectId, month, fuel } }),
  create: (data: FuelEntryWrite) => api.post<SavedFuelEntry>('/api/v1/fuel/entries', data),
  update: (id: string, data: FuelEntryWrite) => api.put<SavedFuelEntry>(`/api/v1/fuel/entries/${id}`, data),
  void: (id: string, projectId: string, reason: string) => api.post<FuelEntry>(`/api/v1/fuel/entries/${id}/void`, { projectId, reason }),
  createMachine: (data: FuelMachineWrite) => api.post<FuelMachine>('/api/v1/fuel/machines', data),
  updateMachine: (id: string, data: FuelMachineWrite) => api.put<FuelMachine>(`/api/v1/fuel/machines/${id}`, data),
  createPayment: (data: FuelPaymentWrite) => api.post<{ entry: PumpLine; warnings: { kind: string; message: string }[] }>('/api/v1/fuel/payments', data),
  voidPayment: (id: string, projectId: string, reason: string) => api.post(`/api/v1/fuel/payments/${id}/void`, { projectId, reason }),
  /** A payment's receipt (photo or PDF); returns the stored file's address to save with the payment. */
  uploadPaymentReceipt: (file: File) => { const fd = new FormData(); fd.append('file', file); return api.post<{ url: string }>('/api/v1/fuel/payments/upload', fd) },
  attachPaymentReceipt: (id: string, projectId: string, receiptUrl: string) => api.post<PumpLine>(`/api/v1/fuel/payments/${id}/receipt`, { projectId, receiptUrl }),
  updateSupplier: (id: string, data: FuelSupplierWrite) => api.put<FuelSupplier>(`/api/v1/fuel/suppliers/${id}`, data),
}
