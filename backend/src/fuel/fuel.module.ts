import { Module } from '@nestjs/common'
import { TypeOrmModule } from '@nestjs/typeorm'
import { ProjectsModule } from '../projects/projects.module'
import { FleetLog } from '../fleet/fleet-log.entity'
import { FuelEntry, FuelMachine, FuelSupplier, FuelSupplierEntry } from './fuel.entity'
import { FuelController, FuelReportFileController } from './fuel.controller'
import { FuelService } from './fuel.service'
import { StorageModule } from '../storage/storage.module'

@Module({
  imports: [ProjectsModule, StorageModule, TypeOrmModule.forFeature([FuelEntry, FuelMachine, FuelSupplier, FuelSupplierEntry, FleetLog])],
  controllers: [FuelController, FuelReportFileController],
  providers: [FuelService],
  exports: [FuelService],
})
export class FuelModule {}
