import {
  Controller,
  Post,
  Get,
  Param,
  HttpCode,
  HttpStatus,
  BadRequestException,
  NotFoundException,
  Req,
} from '@nestjs/common';
import type { FastifyRequest } from 'fastify';
import { UploadsService } from './uploads.service';

@Controller('uploads')
export class UploadsController {
  constructor(private readonly uploadsService: UploadsService) {}

  @Post()
  @HttpCode(HttpStatus.ACCEPTED)
  async upload(@Req() req: FastifyRequest) {
    const data = await req.file();

    if (!data) {
      throw new BadRequestException('No file provided');
    }

    if (!data.filename.endsWith('.csv')) {
      throw new BadRequestException('Only CSV files are supported');
    }

    const job = await this.uploadsService.enqueueUpload(data);

    return {
      jobId: job.id,
      message: 'File received and queued for processing',
    };
  }

  @Get(':jobId/status')
  async getStatus(@Param('jobId') jobId: string) {
    const status = await this.uploadsService.getJobStatus(jobId);

    if (!status) {
      throw new NotFoundException(`Job ${jobId} not found`);
    }

    return status;
  }
}
