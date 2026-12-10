import { Module } from '@nestjs/common'
import { TypeOrmModule } from '@nestjs/typeorm'
import { ProjectsModule } from '../projects/projects.module'
import { VscColumn, VscDailyLog, VscEvent, VscLoadTest, VscWork } from './vsc.entity'
import { VscController } from './vsc.controller'
import { VscService } from './vsc.service'

@Module({
  imports: [ProjectsModule, TypeOrmModule.forFeature([VscWork, VscColumn, VscDailyLog, VscLoadTest, VscEvent])],
  controllers: [VscController],
  providers: [VscService],
  exports: [VscService],
})
export class VscModule {}
