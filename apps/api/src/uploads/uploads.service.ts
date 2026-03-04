import { Inject, Injectable } from '@nestjs/common';
import { InjectQueue } from '@nestjs/bullmq';
import { Queue } from 'bullmq';
import { MultipartFile } from '@fastify/multipart';
import { NodePgDatabase } from 'drizzle-orm/node-postgres';
import * as fs from 'fs';
import * as path from 'path';
import * as crypto from 'crypto';
import { pipeline } from 'stream/promises';
import { DRIZZLE } from '../database/database.module';
import * as schema from '../database/schema';
import { eq } from 'drizzle-orm';
import { CSV_PROCESSING_QUEUE } from './uploads.constants';

@Injectable()
export class UploadsService {
  constructor(
    @InjectQueue(CSV_PROCESSING_QUEUE) private readonly csvQueue: Queue,
    @Inject(DRIZZLE) private readonly db: NodePgDatabase<typeof schema>,
  ) {}

  async enqueueUpload(file: MultipartFile) {
    const jobId = crypto.randomUUID();
    const uploadsDir = path.resolve(process.cwd(), 'uploads');

    if (!fs.existsSync(uploadsDir)) {
      fs.mkdirSync(uploadsDir, { recursive: true });
    }

    const filePath = path.join(uploadsDir, `${jobId}.csv`);
    await pipeline(file.file, fs.createWriteStream(filePath));

    await this.db.insert(schema.uploadJobs).values({
      id: jobId,
      filename: file.filename,
      status: 'pending',
    });

    const job = await this.csvQueue.add(
      'process-csv',
      { jobId, filePath, filename: file.filename },
      { jobId, attempts: 3, backoff: { type: 'exponential', delay: 5000 } },
    );

    return job;
  }

  async getJobStatus(jobId: string) {
    const [row] = await this.db
      .select()
      .from(schema.uploadJobs)
      .where(eq(schema.uploadJobs.id, jobId))
      .limit(1);

    if (!row) return null;

    return {
      jobId: row.id,
      filename: row.filename,
      status: row.status,
      totalRows: row.totalRows ? Number(row.totalRows) : null,
      processedRows: row.processedRows ? Number(row.processedRows) : 0,
      skippedRows: row.skippedRows ? Number(row.skippedRows) : 0,
      progress:
        row.totalRows && Number(row.totalRows) > 0
          ? Math.round(
              (Number(row.processedRows) / Number(row.totalRows)) * 100,
            )
          : 0,
      errorMessage: row.errorMessage,
      createdAt: row.createdAt,
      completedAt: row.completedAt,
    };
  }
}
