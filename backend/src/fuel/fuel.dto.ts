import { Type } from 'class-transformer'
import { IsBoolean, IsDateString, IsIn, IsNotEmpty, IsNumber, IsOptional, IsString, IsUUID, Matches, MaxLength, Min, ValidateIf } from 'class-validator'
import { FUEL_ENTRY_TYPES, FUEL_TYPES, MACHINE_OWNERSHIP, METER_UNITS, PAYMENT_MODES } from './fuel.entity'

/** A web address the storage service handed back: http(s) only, so a link can never run script. */
const RECEIPT_URL = /^https?:\/\/[^\s]+$/i

export class FuelRegisterQueryDto {
  @IsUUID() projectId: string
  /** ISO dates. Default: this month so far. */
  @IsOptional() @IsDateString() from?: string
  @IsOptional() @IsDateString() to?: string
}

export class FuelReportQueryDto {
  @IsUUID() projectId: string
  /** The month, as YYYY-MM. */
  @Matches(/^\d{4}-(0[1-9]|1[0-2])$/, { message: 'month must be YYYY-MM' }) month: string
  @IsOptional() @IsIn(FUEL_TYPES) fuel?: (typeof FUEL_TYPES)[number]
}

/** A report download link, as the browser opens it: the report it names, whom it was made for, and its signature. */
export class FuelReportFileQueryDto extends FuelReportQueryDto {
  @IsUUID() uid: string
  @Matches(/^\d{1,12}$/, { message: 'exp must be a whole number' }) exp: string
  @Matches(/^[0-9a-f]{32}$/, { message: 'sig is not a link signature' }) sig: string
}

export class FuelEntryDto {
  @IsUUID() projectId: string
  @IsIn(FUEL_ENTRY_TYPES) entryType: (typeof FUEL_ENTRY_TYPES)[number]
  @IsOptional() @IsIn(FUEL_TYPES) fuelType?: (typeof FUEL_TYPES)[number]
  @IsDateString() date: string
  /** Signed only for adjustments. */
  @Type(() => Number) @IsNumber({ maxDecimalPlaces: 2 }) litres: number
  @IsOptional() @Type(() => Number) @IsNumber({ maxDecimalPlaces: 2 }) @Min(0) rate?: number | null
  @IsOptional() @Type(() => Number) @IsNumber({ maxDecimalPlaces: 2 }) @Min(0) amount?: number | null
  @IsOptional() @IsString() @MaxLength(160) supplier?: string | null
  /** A supplier on the list. Without one, a purchase is from the default supplier unless another is named. */
  @IsOptional() @IsUUID() supplierId?: string | null
  @IsOptional() @IsString() @MaxLength(80) billNo?: string | null
  @ValidateIf(o => o.entryType === 'issue') @IsUUID() machineId?: string | null
  @IsOptional() @IsString() @MaxLength(120) operator?: string | null
  /** Decimal hours (1094 h 48 min is 1094.8) or km. Two places keep hour meters to the minute. */
  @IsOptional() @Type(() => Number) @IsNumber({ maxDecimalPlaces: 2 }) @Min(0) meterReading?: number | null
  @IsOptional() @IsString() @MaxLength(1000) remarks?: string | null
  @IsOptional() @IsString() @MaxLength(500) photoUrl?: string | null
}

export class FuelVoidDto {
  @IsUUID() projectId: string
  @IsString() @IsNotEmpty() @MaxLength(500) reason: string
}

export class FuelMachineDto {
  @IsUUID() projectId: string
  @IsString() @IsNotEmpty() @MaxLength(120) name: string
  @IsOptional() @IsString() @MaxLength(60) kind?: string | null
  @IsIn(MACHINE_OWNERSHIP) ownership: (typeof MACHINE_OWNERSHIP)[number]
  @ValidateIf(o => o.ownership === 'hired' || o.ownership === 'staff')
  @IsString() @IsNotEmpty({ message: 'Name the hire firm, or the staff member the vehicle belongs to' }) @MaxLength(160) ownerName?: string | null
  @IsOptional() @IsUUID() assetId?: string | null
  @IsOptional() @IsString() @MaxLength(120) operator?: string | null
  @IsIn(FUEL_TYPES) fuelType: (typeof FUEL_TYPES)[number]
  @IsIn(METER_UNITS) meterUnit: (typeof METER_UNITS)[number]
  /** An hour meter read in hours and minutes (the DG panel). Left out: kept as it is, or for a new machine, worked out from its name. */
  @IsOptional() @IsBoolean() meterMinutes?: boolean
  @IsOptional() @IsString() @MaxLength(300) logbookNames?: string | null
  @IsOptional() @IsBoolean() active?: boolean
}

export class FuelPaymentDto {
  @IsUUID() projectId: string
  /** Default: the project's default supplier. */
  @IsOptional() @IsUUID() supplierId?: string | null
  @IsDateString() date: string
  @Type(() => Number) @IsNumber({ maxDecimalPlaces: 2 }) @Min(1) amount: number
  @IsOptional() @IsIn(PAYMENT_MODES) mode?: (typeof PAYMENT_MODES)[number] | null
  /** The bank's transaction reference or the cheque number. */
  @IsOptional() @IsString() @MaxLength(80) reference?: string | null
  @IsOptional() @IsString() @MaxLength(1000) remarks?: string | null
  /** The bank's confirmation or the cheque, from POST /fuel/payments/upload. */
  @IsOptional() @IsString() @MaxLength(1000) @Matches(RECEIPT_URL, { message: 'The receipt must be a file uploaded to the app' }) receiptUrl?: string | null
  /** One per payment form, so a retry after a lost reply is not saved twice. */
  @IsOptional() @IsString() @Matches(/^[A-Za-z0-9-]{8,64}$/, { message: 'Invalid request key' }) requestKey?: string | null
}

/** A receipt for a payment already recorded (one recorded before receipts could be uploaded). */
export class FuelPaymentReceiptDto {
  @IsUUID() projectId: string
  @IsString() @MaxLength(1000) @Matches(RECEIPT_URL, { message: 'The receipt must be a file uploaded to the app' }) receiptUrl: string
}

export class FuelSupplierDto {
  @IsUUID() projectId: string
  @IsString() @IsNotEmpty() @MaxLength(160) name: string
  /** Rupees per litre now. */
  @IsOptional() @Type(() => Number) @IsNumber({ maxDecimalPlaces: 2 }) @Min(1) rate?: number | null
  @IsOptional() @IsBoolean() isDefault?: boolean
  @IsOptional() @IsBoolean() active?: boolean
}
