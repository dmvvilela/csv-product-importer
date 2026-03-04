import { Processor, WorkerHost } from '@nestjs/bullmq';
import { Inject, Logger } from '@nestjs/common';
import { Job } from 'bullmq';
import { NodePgDatabase } from 'drizzle-orm/node-postgres';
import * as fs from 'fs';
import { parse } from 'fast-csv';
import { eq, sql } from 'drizzle-orm';
import { DRIZZLE } from '../database/database.module';
import * as schema from '../database/schema';
import { ExchangeRatesService } from './exchange-rates.service';
import { CSV_PROCESSING_QUEUE } from './uploads.constants';
import { BomStripper } from './bom-stripper';

interface CsvRow {
  name: string;
  price: string;
  expiration: string;
}

interface ProcessCsvJobData {
  jobId: string;
  filePath: string;
  filename: string;
}

const BATCH_SIZE = 1000;
// eslint-disable-next-line no-control-regex
const CONTROL_CHARS_RE = /[\u0000-\u0008\u000B\u000C\u000E-\u001F\u007F]/g;

@Processor(CSV_PROCESSING_QUEUE)
export class CsvProcessingProcessor extends WorkerHost {
  private readonly logger = new Logger(CsvProcessingProcessor.name);

  constructor(
    @Inject(DRIZZLE) private readonly db: NodePgDatabase<typeof schema>,
    private readonly exchangeRatesService: ExchangeRatesService,
  ) {
    super();
  }

  async process(job: Job<ProcessCsvJobData>): Promise<void> {
    const { jobId, filePath } = job.data;
    this.logger.log(`Processing CSV job ${jobId}`);

    try {
      const [existing] = await this.db
        .select({ status: schema.uploadJobs.status })
        .from(schema.uploadJobs)
        .where(eq(schema.uploadJobs.id, jobId))
        .limit(1);

      if (existing?.status === 'completed') {
        this.logger.log(`Job ${jobId} already completed, skipping`);
        return;
      }

      await this.db
        .update(schema.uploadJobs)
        .set({ status: 'processing' })
        .where(eq(schema.uploadJobs.id, jobId));

      const exchangeRates = await this.exchangeRatesService.fetchRates('usd');

      const { rows, totalRows, skippedRows } = await this.parseAndInsert(
        filePath,
        exchangeRates,
        jobId,
        job,
      );

      await this.db
        .update(schema.uploadJobs)
        .set({
          status: 'completed',
          totalRows: String(totalRows),
          processedRows: String(rows),
          skippedRows: String(skippedRows),
          completedAt: new Date(),
        })
        .where(eq(schema.uploadJobs.id, jobId));

      this.logger.log(
        `Job ${jobId} completed: ${rows} inserted, ${skippedRows} skipped`,
      );
    } catch (error) {
      this.logger.error(`Job ${jobId} failed`, error);

      await this.db
        .update(schema.uploadJobs)
        .set({
          status: 'failed',
          errorMessage:
            error instanceof Error ? error.message : 'Unknown error',
        })
        .where(eq(schema.uploadJobs.id, jobId));

      throw error;
    } finally {
      if (fs.existsSync(filePath)) {
        fs.unlinkSync(filePath);
      }
    }
  }

  private parseAndInsert(
    filePath: string,
    exchangeRates: Record<string, number>,
    jobId: string,
    job: Job,
  ): Promise<{ rows: number; totalRows: number; skippedRows: number }> {
    if (!fs.existsSync(filePath)) {
      throw new Error(
        `CSV file not found: ${filePath} — it may have been deleted after a previous attempt`,
      );
    }

    return new Promise((resolve, reject) => {
      const stream = fs.createReadStream(filePath).pipe(new BomStripper());
      let batch: (typeof schema.products.$inferInsert)[] = [];
      let processedRows = 0;
      let totalRows = 0;
      let skippedRows = 0;

      const flushBatch = async () => {
        if (batch.length === 0) return;
        // Deduplicate within the batch by name (keep last occurrence)
        const seen = new Map<string, (typeof batch)[0]>();
        for (const row of batch) seen.set(row.name, row);
        const deduped = Array.from(seen.values());
        await this.db
          .insert(schema.products)
          .values(deduped)
          .onConflictDoUpdate({
            target: schema.products.name,
            set: {
              price: sql`excluded.price`,
              expiration: sql`excluded.expiration`,
              exchangeRates: sql`excluded.exchange_rates`,
              uploadedAt: sql`now()`,
            },
          });
        processedRows += deduped.length;
        batch = [];

        await this.db
          .update(schema.uploadJobs)
          .set({ processedRows: String(processedRows) })
          .where(eq(schema.uploadJobs.id, jobId));

        await job.updateProgress(
          totalRows > 0 ? Math.round((processedRows / totalRows) * 100) : 0,
        );
      };

      stream
        .pipe(
          parse<CsvRow, CsvRow>({
            headers: true,
            delimiter: ';',
            quote: '"', // respect quoted fields (handles semicolons inside names)
            trim: true,
            ignoreEmpty: true,
          }),
        )
        .on('data', (row: CsvRow) => {
          totalRows++;

          // Sanitise name: strip control characters and null bytes, keep all valid Unicode
          const name = row.name?.replace(CONTROL_CHARS_RE, '').trim();

          if (!name) {
            skippedRows++;
            return;
          }

          const price = parseFloat((row.price ?? '').replace(/[$,]/g, ''));
          const expiration = this.parseDate(row.expiration);

          if (isNaN(price) || !expiration) {
            skippedRows++;
            this.logger.warn(`Skipping invalid row: ${JSON.stringify(row)}`);
            return;
          }

          batch.push({
            name,
            price: String(price),
            expiration,
            exchangeRates,
          });

          if (batch.length >= BATCH_SIZE) {
            stream.pause();
            flushBatch()
              .then(() => stream.resume())
              .catch((err: unknown) =>
                reject(err instanceof Error ? err : new Error(String(err))),
              );
          }
        })
        .on('end', () => {
          flushBatch()
            .then(() =>
              resolve({ rows: processedRows, totalRows, skippedRows }),
            )
            .catch((err: unknown) =>
              reject(err instanceof Error ? err : new Error(String(err))),
            );
        })
        .on('error', reject);
    });
  }

  private parseDate(dateStr: string): string | null {
    try {
      const [month, day, year] = dateStr.split('/');
      if (!month || !day || !year) return null;
      const date = new Date(Number(year), Number(month) - 1, Number(day));
      if (isNaN(date.getTime())) return null;
      return date.toISOString().split('T')[0];
    } catch {
      return null;
    }
  }
}
