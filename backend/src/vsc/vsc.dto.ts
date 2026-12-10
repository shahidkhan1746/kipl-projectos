import { Type } from 'class-transformer'
import { ArrayMaxSize, ArrayMinSize, IsArray, IsBoolean, IsIn, IsNumber, IsOptional, IsString, IsUUID, MaxLength, Min, ValidateIf, ValidateNested } from 'class-validator'
import { VSC_CAUSES, VSC_PARTIES } from './vsc.entity'

export class VscQueryDto {
  @IsUUID() projectId: string
}

/** One row from a signed daily sheet. Blanks keep what is already recorded. */
export class VscMeasurementRowDto {
  @IsString() @MaxLength(16) label: string
  @IsOptional() @IsString() @MaxLength(10) installedOn?: string | null
  @IsOptional() @IsString() @MaxLength(5) shift?: string | null
  @IsOptional() @IsNumber() depthEglM?: number | null
  @IsOptional() @IsNumber() lengthM?: number | null
  @IsOptional() @IsNumber() stoneBuckets?: number | null
  @IsOptional() @IsNumber() stoneM3?: number | null
  @IsOptional() @IsString() @MaxLength(80) sheetRef?: string | null
}

export class VscMeasurementsDto {
  @IsUUID() projectId: string
  /** Check only: say what would change and which rows are wrong, save nothing. */
  @IsOptional() @IsBoolean() dryRun?: boolean
  @IsArray() @ArrayMinSize(1) @ArrayMaxSize(2000) @ValidateNested({ each: true }) @Type(() => VscMeasurementRowDto)
  rows: VscMeasurementRowDto[]
}

/** Why a day came in low and who it is put down to: a judgement, so managers set it. */
export class VscDailyUpdateDto {
  @IsUUID() projectId: string
  @IsOptional() @ValidateIf((_, v) => v !== null) @IsIn(VSC_CAUSES) cause?: (typeof VSC_CAUSES)[number] | null
  @IsOptional() @ValidateIf((_, v) => v !== null) @IsIn(VSC_PARTIES) party?: (typeof VSC_PARTIES)[number] | null
  @IsOptional() @ValidateIf((_, v) => v !== null) @IsString() @MaxLength(2000) remarks?: string | null
}

export class VscEventUpdateDto {
  @IsUUID() projectId: string
  @IsOptional() @IsIn(['open', 'closed', 'info']) status?: 'open' | 'closed' | 'info'
  @IsOptional() @ValidateIf((_, v) => v !== null) @IsIn(VSC_PARTIES) party?: (typeof VSC_PARTIES)[number] | null
  @IsOptional() @ValidateIf((_, v) => v !== null) @IsString() @MaxLength(2000) followUp?: string | null
}

export class VscStageDto {
  @IsString() @MaxLength(40) label: string
  @IsOptional() @ValidateIf((_, v) => v !== null) @IsNumber() @Min(0) pct?: number | null
  @IsOptional() @ValidateIf((_, v) => v !== null) @IsNumber() @Min(0) theoreticalT?: number | null
  @IsOptional() @ValidateIf((_, v) => v !== null) @IsNumber() @Min(0) actualT?: number | null
  @IsOptional() @ValidateIf((_, v) => v !== null) @IsNumber() @Min(0) holdMin?: number | null
  @IsOptional() @ValidateIf((_, v) => v !== null) @IsNumber() @Min(0) settlementMm?: number | null
}

export class VscSignaturesDto {
  @IsOptional() @ValidateIf((_, v) => v !== null) @IsBoolean() keller?: boolean | null
  @IsOptional() @ValidateIf((_, v) => v !== null) @IsBoolean() kipl?: boolean | null
  @IsOptional() @ValidateIf((_, v) => v !== null) @IsBoolean() ueed?: boolean | null
}

/** The readings of a load test, once the sheet is in hand. */
export class VscTestUpdateDto {
  @IsUUID() projectId: string
  @IsOptional() @ValidateIf((_, v) => v !== null) @IsString() @MaxLength(10) completedOn?: string | null
  @IsOptional() @ValidateIf((_, v) => v !== null) @IsString() @MaxLength(200) location?: string | null
  @IsOptional() @ValidateIf((_, v) => v !== null) @IsNumber() @Min(0) designLoadT?: number | null
  @IsOptional() @ValidateIf((_, v) => v !== null) @IsNumber() @Min(0) maxSettlementMm?: number | null
  @IsOptional() @ValidateIf((_, v) => v !== null) @IsNumber() @Min(0) netSettlementMm?: number | null
  @IsOptional() @ValidateIf((_, v) => v !== null) @IsNumber() @Min(0) reboundMm?: number | null
  @IsOptional() @IsArray() @ArrayMaxSize(30) @ValidateNested({ each: true }) @Type(() => VscStageDto) stages?: VscStageDto[]
  @IsOptional() @ValidateIf((_, v) => v !== null) @ValidateNested() @Type(() => VscSignaturesDto) signatures?: VscSignaturesDto | null
  @IsOptional() @ValidateIf((_, v) => v !== null) @IsString() @MaxLength(2000) resultNote?: string | null
}
