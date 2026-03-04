import {
  pgTable,
  serial,
  text,
  numeric,
  date,
  timestamp,
  jsonb,
  index,
  uniqueIndex,
} from 'drizzle-orm/pg-core';

export const products = pgTable(
  'products',
  {
    id: serial('id').primaryKey(),
    name: text('name').notNull(),
    price: numeric('price', { precision: 12, scale: 2 }).notNull(),
    expiration: date('expiration').notNull(),
    exchangeRates: jsonb('exchange_rates')
      .notNull()
      .$type<Record<string, number>>(),
    uploadedAt: timestamp('uploaded_at').defaultNow().notNull(),
  },
  (table) => [
    uniqueIndex('idx_products_name').on(table.name),
    index('idx_products_price').on(table.price),
    index('idx_products_expiration').on(table.expiration),
    index('idx_products_uploaded_at').on(table.uploadedAt),
  ],
);

export const uploadJobs = pgTable('upload_jobs', {
  id: text('id').primaryKey(),
  filename: text('filename').notNull(),
  status: text('status', {
    enum: ['pending', 'processing', 'completed', 'failed'],
  })
    .notNull()
    .default('pending'),
  totalRows: numeric('total_rows'),
  processedRows: numeric('processed_rows').default('0'),
  skippedRows: numeric('skipped_rows').default('0'),
  errorMessage: text('error_message'),
  createdAt: timestamp('created_at').defaultNow().notNull(),
  completedAt: timestamp('completed_at'),
});

export type Product = typeof products.$inferSelect;
export type NewProduct = typeof products.$inferInsert;
export type UploadJob = typeof uploadJobs.$inferSelect;
export type NewUploadJob = typeof uploadJobs.$inferInsert;
