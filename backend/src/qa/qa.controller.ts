import { Controller, Get, Post, Patch, Delete, Param, Body, Query, UseGuards, Request, HttpCode, HttpStatus, UseInterceptors, UploadedFile, BadRequestException, ServiceUnavailableException } from '@nestjs/common'
import { FileInterceptor } from '@nestjs/platform-express'
import { QaService } from './qa.service'
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard'
import { RolesGuard } from '../auth/guards/roles.guard'
import { Roles } from '../auth/decorators/roles.decorator'
import { UserRole } from '../users/user.entity'

import { ConcreteStrengthPredictorService } from './services/concrete-strength-predictor.service'
import { ConcretePredictionRequestDto } from './dto/concrete-prediction.dto'
import { StorageService } from '../storage/storage.service'
import { QaEquipmentService } from './qa-equipment.service'

/** A site photo: a phone camera at full size is 5–12 MB. */
const PHOTO_MAX_BYTES = 15 * 1024 * 1024
const PHOTO_TYPES = /^image\/(jpeg|png|webp)$/i
/** A calibration certificate: the lab's PDF, or a photo of the paper. */
const CERTIFICATE_TYPES = /^(image\/(jpeg|png|webp)|application\/pdf)$/i

const QA_ROLES = [
  UserRole.SUPER_ADMIN,
  UserRole.ADMIN,
  UserRole.PROJECT_MANAGER,
  UserRole.ENGINEER,
  UserRole.QA_ENGINEER,
]

@Controller('qa')
@UseGuards(JwtAuthGuard)
export class QaController {
  constructor(
    private readonly svc: QaService,
    private readonly concretePredictor: ConcreteStrengthPredictorService,
    private readonly storage: StorageService,
    private readonly equipment: QaEquipmentService,
  ) {}

  /**
   * Photos for inspections and NCRs. They went through /diary/upload, whose
   * roles leave out the QA engineer, so the one person whose job is quality
   * could not attach a photo to a quality record.
   */
  @Post('upload')
  @UseGuards(RolesGuard)
  @Roles(...QA_ROLES)
  @HttpCode(HttpStatus.CREATED)
  @UseInterceptors(FileInterceptor('file', {
    limits: { fileSize: PHOTO_MAX_BYTES, files: 1 },
    fileFilter: (_req, file, done) => done(PHOTO_TYPES.test(file.mimetype) ? null : new BadRequestException('A QA photo must be a JPEG, PNG or WebP image'), PHOTO_TYPES.test(file.mimetype)),
  }))
  async uploadPhoto(@UploadedFile() file: any) {
    if (!file) throw new BadRequestException('Choose a photo to upload')
    const stored = await this.storage.upload(file, 'qa')
    // Evidence on a quality record has to outlive the next deploy, and the
    // server's own disk does not.
    if (!/^https?:\/\//i.test(stored.url) || (process.env.NODE_ENV === 'production' && stored.url.includes('/api/v1/files?'))) {
      throw new ServiceUnavailableException('Photo storage is not set up (Cloudinary or S3 under Settings, Storage), so the photo would be lost on the next deploy.')
    }
    return stored
  }

  // ── The site lab's CTM and its calibrations ─────────────────────────────

  @Post('certificates/upload')
  @UseGuards(RolesGuard)
  @Roles(...QA_ROLES)
  @HttpCode(HttpStatus.CREATED)
  @UseInterceptors(FileInterceptor('file', {
    limits: { fileSize: PHOTO_MAX_BYTES, files: 1 },
    fileFilter: (_req, file, done) => done(CERTIFICATE_TYPES.test(file.mimetype) ? null : new BadRequestException('A certificate must be a PDF or a JPEG, PNG or WebP photo'), CERTIFICATE_TYPES.test(file.mimetype)),
  }))
  async uploadCertificate(@UploadedFile() file: any) {
    if (!file) throw new BadRequestException('Choose the certificate to upload')
    const stored = await this.storage.upload(file, 'qa-certificates')
    if (!/^https?:\/\//i.test(stored.url) || (process.env.NODE_ENV === 'production' && stored.url.includes('/api/v1/files?'))) {
      throw new ServiceUnavailableException('File storage is not set up (Cloudinary or S3 under Settings, Storage), so the certificate would be lost on the next deploy.')
    }
    return stored
  }

  @Get('equipment')
  listEquipment(@Query('projectId') pid: string) { return this.equipment.list(pid) }

  @Post('equipment')
  @UseGuards(RolesGuard)
  @Roles(...QA_ROLES)
  createEquipment(@Body() body: any) { return this.equipment.create(body) }

  @Patch('equipment/:id')
  @UseGuards(RolesGuard)
  @Roles(...QA_ROLES)
  updateEquipment(@Param('id') id: string, @Body() body: any) { return this.equipment.update(id, body) }

  @Post('equipment/:id/calibrations')
  @UseGuards(RolesGuard)
  @Roles(...QA_ROLES)
  addCalibration(@Param('id') id: string, @Body() body: any, @Request() req: any) {
    return this.equipment.addCalibration(id, body, req.user?.name ?? req.user?.email)
  }

  @Delete('calibrations/:id')
  @UseGuards(RolesGuard)
  @Roles(...QA_ROLES)
  removeCalibration(@Param('id') id: string) { return this.equipment.removeCalibration(id) }

  @Get('dashboard')
  dashboard(@Query('projectId') pid: string) { return this.svc.dashboard(pid) }

  // Checklists
  @Get('checklists')
  list(@Query('projectId') pid: string, @Query('category') cat?: string) { return this.svc.listChecklists(pid, cat) }

  @Post('checklists/seed')
  @UseGuards(RolesGuard)
  @Roles(...QA_ROLES)
  @HttpCode(HttpStatus.CREATED)
  seed(@Body('projectId') pid: string) { return this.svc.seedChecklists(pid) }

  @Post('checklists')
  @UseGuards(RolesGuard)
  @Roles(...QA_ROLES)
  @HttpCode(HttpStatus.CREATED)
  create(@Body() body: any) { return this.svc.createChecklist(body) }

  @Get('checklists/:id')
  getOne(@Param('id') id: string) { return this.svc.getChecklist(id) }

  // Inspections
  @Get('inspections')
  inspections(@Query() q: any) { return this.svc.listInspections({ projectId:q.projectId, workItem:q.workItem, result:q.result, fromDate:q.fromDate, toDate:q.toDate, limit:q.limit }) }

  @Post('inspections')
  @UseGuards(RolesGuard)
  @Roles(...QA_ROLES)
  @HttpCode(HttpStatus.CREATED)
  createInsp(@Body() body: any, @Request() req: any) {
    return this.svc.createInspection({
      ...body,
      inspectedBy: req.user?.name ?? req.user?.id,
    })
  }

  @Get('inspections/:id')
  getInsp(@Param('id') id: string) { return this.svc.getInspection(id) }

  @Patch('inspections/:id')
  @UseGuards(RolesGuard)
  @Roles(...QA_ROLES)
  updateInsp(@Param('id') id: string, @Body() body: any) { return this.svc.updateInspection(id, body) }

  // NCRs
  @Get('ncrs')
  ncrs(@Query() q: any) { return this.svc.listNcrs({ projectId:q.projectId, status:q.status, severity:q.severity, limit:q.limit }) }

  @Post('ncrs')
  @UseGuards(RolesGuard)
  @Roles(...QA_ROLES)
  @HttpCode(HttpStatus.CREATED)
  createNcr(@Body() body: any, @Request() req: any) {
    return this.svc.createNcr({
      ...body,
      raisedBy: req.user?.name ?? req.user?.id,
    })
  }

  @Patch('ncrs/:id/verify')
  @UseGuards(RolesGuard)
  @Roles(...QA_ROLES)
  verifyNcr(@Param('id') id: string, @Request() req: any) {
    return this.svc.verifyNcr(id, req.user?.id)
  }

  @Patch('ncrs/:id/close')
  @UseGuards(RolesGuard)
  @Roles(...QA_ROLES)
  closeNcr(@Param('id') id: string, @Body() body: any, @Request() req: any) {
    return this.svc.closeNcr(id, { ...body, closedBy: req.user?.id })
  }

  // ── ML Concrete Compressive Strength Prediction ──────────────────────────
  @Get('concrete/mix-grades')
  getConcreteGradeConfigs() {
    return this.concretePredictor.getGradeConfigs()
  }

  @Post('concrete/predict')
  @UseGuards(RolesGuard)
  @Roles(...QA_ROLES)
  @HttpCode(HttpStatus.OK)
  predictConcreteStrength(@Body() dto: ConcretePredictionRequestDto) {
    return this.concretePredictor.predict28DayStrength(dto)
  }

  // ── Cube Testing Laboratory ───────────────────────────────
  @Get('cube-tests')
  listCubeTests(@Query('projectId') projectId: string, @Query('status') status?: string) {
    return this.svc.listCubeTests(projectId, status)
  }

  @Post('cube-tests')
  @UseGuards(RolesGuard)
  @Roles(...QA_ROLES)
  @HttpCode(HttpStatus.CREATED)
  createCubeTest(@Body() body: any, @Request() req: any) {
    return this.svc.createCubeTest({
      ...body,
      technicianName: body.technicianName || req.user?.name || 'Site QA Engineer',
    })
  }

  @Post('cube-tests/:id/break-7d')
  @UseGuards(RolesGuard)
  @Roles(...QA_ROLES)
  @HttpCode(HttpStatus.OK)
  record7DayBreak(@Param('id') id: string, @Body() body: any) {
    return this.svc.record7DayBreak(id, body)
  }

  @Post('cube-tests/:id/break-28d')
  @UseGuards(RolesGuard)
  @Roles(...QA_ROLES)
  @HttpCode(HttpStatus.OK)
  record28DayBreak(@Param('id') id: string, @Body() body: any) {
    return this.svc.record28DayBreak(id, body)
  }

  /** The register's S.No, cube weights and KIPL/UEED signatures, filled in from the book. */
  @Patch('cube-tests/:id')
  @UseGuards(RolesGuard)
  @Roles(...QA_ROLES)
  updateCubeRegister(@Param('id') id: string, @Body() body: any) {
    return this.svc.updateCubeRegister(id, body)
  }

  @Delete('cube-tests/:id')
  @UseGuards(RolesGuard)
  @Roles(...QA_ROLES)
  deleteCubeTest(@Param('id') id: string) {
    return this.svc.deleteCubeTest(id)
  }
}
