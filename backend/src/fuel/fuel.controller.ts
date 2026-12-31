import { BadRequestException, Body, Controller, Get, Param, ParseUUIDPipe, Post, Put, Query, Request, Res, ServiceUnavailableException, UploadedFile, UseGuards, UseInterceptors } from '@nestjs/common'
import type { Response } from 'express'
import { Public } from '../auth/decorators/public.decorator'
import { FileInterceptor } from '@nestjs/platform-express'
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard'
import { RolesGuard } from '../auth/guards/roles.guard'
import { Roles } from '../auth/decorators/roles.decorator'
import { User, UserRole } from '../users/user.entity'
import { FuelService } from './fuel.service'
import { FuelEntryDto, FuelMachineDto, FuelPaymentDto, FuelPaymentReceiptDto, FuelRegisterQueryDto, FuelSupplierDto, FuelVoidDto, FuelReportQueryDto, FuelReportFileQueryDto } from './fuel.dto'
import { StorageService } from '../storage/storage.service'

/** The same people who keep the Fleet logbook record fuel; managers correct and void. */
const RECORD = [UserRole.SUPER_ADMIN, UserRole.ADMIN, UserRole.PROJECT_MANAGER, UserRole.ENGINEER, UserRole.SUPERVISOR]
const MANAGE = [UserRole.SUPER_ADMIN, UserRole.ADMIN, UserRole.PROJECT_MANAGER]
const READ = [...RECORD, UserRole.ACCOUNTS, UserRole.ACCOUNTANT]
/** Money paid to the pump, and its price: managers and accounts, not the site. */
/** Receipts: a photo or a PDF, at most 20 MB. */
const RECEIPT_MAX_BYTES = 20 * 1024 * 1024
const RECEIPT_TYPES = /^(image\/(jpeg|png|webp)|application\/pdf)$/i

const PAY = [UserRole.SUPER_ADMIN, UserRole.ADMIN, UserRole.PROJECT_MANAGER, UserRole.ACCOUNTS, UserRole.ACCOUNTANT]

@Controller('fuel')
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles(...READ)
export class FuelController {
  constructor(private readonly service: FuelService, private readonly storage: StorageService) {}

  @Get() register(@Query() q: FuelRegisterQueryDto, @Request() req: { user: User }) { return this.service.register(q, req.user) }

  /** The month as a report, for whoever can read the register. */
  @Get('report') report(@Query() q: FuelReportQueryDto, @Request() req: { user: User }) { return this.service.report(q, req.user) }

  /** A ten-minute link to the month's report as a PDF, for the app to open in the phone's browser. */
  @Get('report/link') reportLink(@Query() q: FuelReportQueryDto, @Request() req: { user: User }) { return this.service.reportLink(q, req.user) }

  @Post('entries') @Roles(...RECORD)
  create(@Body() dto: FuelEntryDto, @Request() req: { user: User }) { return this.service.createEntry(dto, req.user) }

  @Put('entries/:id') @Roles(...MANAGE)
  update(@Param('id', ParseUUIDPipe) id: string, @Body() dto: FuelEntryDto, @Request() req: { user: User }) { return this.service.updateEntry(id, dto, req.user) }

  @Post('entries/:id/void') @Roles(...MANAGE)
  void(@Param('id', ParseUUIDPipe) id: string, @Body() dto: FuelVoidDto, @Request() req: { user: User }) { return this.service.voidEntry(id, dto, req.user) }

  @Post('payments') @Roles(...PAY)
  createPayment(@Body() dto: FuelPaymentDto, @Request() req: { user: User }) { return this.service.createPayment(dto, req.user) }

  /**
   * A payment's receipt, a photo or PDF of the bank's confirmation or the
   * cheque. Returns { url } to send with the payment. Limited before the file
   * is buffered: 20 MB, and JPEG, PNG, WebP or PDF only (no SVG, which can
   * carry script). Refused unless it lands in durable storage: the server's
   * own disk is wiped on every deploy, and a receipt link that dies is worse
   * than none.
   */
  @Post('payments/upload') @Roles(...PAY)
  @UseInterceptors(FileInterceptor('file', {
    limits: { fileSize: RECEIPT_MAX_BYTES, files: 1 },
    fileFilter: (_req, file, done) => done(RECEIPT_TYPES.test(file.mimetype) ? null : new BadRequestException('A receipt must be a photo (JPEG, PNG or WebP) or a PDF'), RECEIPT_TYPES.test(file.mimetype)),
  }))
  async uploadReceipt(@UploadedFile() file: any) {
    if (!file) throw new BadRequestException('Choose the receipt to upload')
    const stored = await this.storage.upload(file, 'fuel-payments')
    if (!/^https?:\/\//i.test(stored.url) || (process.env.NODE_ENV === 'production' && stored.url.includes('/api/v1/files?'))) {
      throw new ServiceUnavailableException('Receipt storage is not available right now (Cloudinary or S3 under Settings, Storage). The payment can be saved without the receipt and the receipt attached later.')
    }
    return stored
  }

  @Post('payments/:id/receipt') @Roles(...PAY)
  attachReceipt(@Param('id', ParseUUIDPipe) id: string, @Body() dto: FuelPaymentReceiptDto, @Request() req: { user: User }) {
    return this.service.attachReceipt(id, dto, req.user)
  }

  @Post('payments/:id/void') @Roles(...PAY)
  voidPayment(@Param('id', ParseUUIDPipe) id: string, @Body() dto: FuelVoidDto, @Request() req: { user: User }) { return this.service.voidPayment(id, dto, req.user) }

  @Post('suppliers') @Roles(...PAY)
  createSupplier(@Body() dto: FuelSupplierDto, @Request() req: { user: User }) { return this.service.saveSupplier(null, dto, req.user) }

  @Put('suppliers/:id') @Roles(...PAY)
  updateSupplier(@Param('id', ParseUUIDPipe) id: string, @Body() dto: FuelSupplierDto, @Request() req: { user: User }) { return this.service.saveSupplier(id, dto, req.user) }

  @Post('machines') @Roles(...MANAGE)
  createMachine(@Body() dto: FuelMachineDto, @Request() req: { user: User }) { return this.service.createMachine(dto, req.user) }

  @Put('machines/:id') @Roles(...MANAGE)
  updateMachine(@Param('id', ParseUUIDPipe) id: string, @Body() dto: FuelMachineDto, @Request() req: { user: User }) { return this.service.updateMachine(id, dto, req.user) }
}

/**
 * The PDF a report link opens. The phone's browser is not signed in, so this
 * route is public: the link's signature, and the user it names checked again
 * in FuelService.reportFile, are what authorise it.
 */
@Public()
@Controller('fuel')
export class FuelReportFileController {
  constructor(private readonly service: FuelService) {}

  @Get('report/file')
  async file(@Query() q: FuelReportFileQueryDto, @Res() res: Response) {
    const { pdf, fileName } = await this.service.reportFile(q, READ)
    res.set({
      'Content-Type': 'application/pdf',
      'Content-Disposition': `attachment; filename="${fileName}"`,
      'Content-Length': String(pdf.length),
      // The report carries the month's money: no shared cache keeps a copy.
      'Cache-Control': 'private, no-store',
    })
    res.end(pdf)
  }
}
