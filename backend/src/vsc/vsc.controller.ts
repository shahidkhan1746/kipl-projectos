import { Body, Controller, Get, HttpCode, Param, ParseUUIDPipe, Post, Put, Query, Request, UseGuards } from '@nestjs/common'
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard'
import { RolesGuard } from '../auth/guards/roles.guard'
import { Roles } from '../auth/decorators/roles.decorator'
import { User, UserRole } from '../users/user.entity'
import { VscService } from './vsc.service'
import { VscDailyUpdateDto, VscEventUpdateDto, VscMeasurementsDto, VscQueryDto, VscTestUpdateDto } from './vsc.dto'

/** Engineers and QA enter the signed sheets and test readings; managers too. */
const MANAGE = [UserRole.SUPER_ADMIN, UserRole.ADMIN, UserRole.PROJECT_MANAGER, UserRole.ENGINEER, UserRole.QA_ENGINEER]
/** Accounts read it for billing, liaison for delay claims, supervisors for the site. */
const READ = [...MANAGE, UserRole.SUPERVISOR, UserRole.ACCOUNTS, UserRole.ACCOUNTANT, UserRole.LIAISON_OFFICER]

@Controller('vsc')
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles(...READ)
export class VscController {
  constructor(private readonly service: VscService) {}

  @Get() register(@Query() q: VscQueryDto, @Request() req: { user: User }) { return this.service.register(q, req.user) }

  @Get('columns') columns(@Query() q: VscQueryDto, @Request() req: { user: User }) { return this.service.columnList(q, req.user) }

  @Put('columns/measurements') @Roles(...MANAGE)
  measurements(@Body() dto: VscMeasurementsDto, @Request() req: { user: User }) { return this.service.saveMeasurements(dto, req.user) }

  /** Re-sends the register to the AI vault; the indexing runs in the background. */
  @Post('reindex') @HttpCode(202) @Roles(...MANAGE)
  reindex(@Body() q: VscQueryDto, @Request() req: { user: User }) { return this.service.reindex(q, req.user) }

  @Put('daily/:id') @Roles(...MANAGE)
  daily(@Param('id', ParseUUIDPipe) id: string, @Body() dto: VscDailyUpdateDto, @Request() req: { user: User }) { return this.service.updateDaily(id, dto, req.user) }

  @Put('events/:id') @Roles(...MANAGE)
  event(@Param('id', ParseUUIDPipe) id: string, @Body() dto: VscEventUpdateDto, @Request() req: { user: User }) { return this.service.updateEvent(id, dto, req.user) }

  @Put('tests/:id') @Roles(...MANAGE)
  test(@Param('id', ParseUUIDPipe) id: string, @Body() dto: VscTestUpdateDto, @Request() req: { user: User }) { return this.service.updateTest(id, dto, req.user) }
}
