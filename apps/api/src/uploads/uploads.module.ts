import { Module } from '@nestjs/common';
import { BullModule } from '@nestjs/bullmq';
import { UploadsController } from './uploads.controller';
import { UploadsService } from './uploads.service';
import { CsvProcessingProcessor } from './csv-processing.processor';
import { ExchangeRatesService } from './exchange-rates.service';
import { CSV_PROCESSING_QUEUE } from './uploads.constants';

@Module({
  imports: [
    BullModule.registerQueue({
      name: CSV_PROCESSING_QUEUE,
    }),
  ],
  controllers: [UploadsController],
  providers: [UploadsService, CsvProcessingProcessor, ExchangeRatesService],
})
export class UploadsModule {}
