import { Inject, Injectable } from '@nestjs/common';
import { NodePgDatabase } from 'drizzle-orm/node-postgres';
import { asc, desc, ilike, count, sql } from 'drizzle-orm';
import { DRIZZLE } from '../database/database.module';
import * as schema from '../database/schema';
import { ProductsQueryDto } from './products.query.dto';

@Injectable()
export class ProductsService {
  constructor(
    @Inject(DRIZZLE) private readonly db: NodePgDatabase<typeof schema>,
  ) {}

  async reset(): Promise<void> {
    await this.db.execute(sql`TRUNCATE TABLE products RESTART IDENTITY`);
  }

  async findAll(query: ProductsQueryDto) {
    const {
      search,
      sortBy = 'uploadedAt',
      sortOrder = 'desc',
      page = 1,
      limit = 20,
    } = query;
    const offset = (page - 1) * limit;

    const conditions = search
      ? ilike(schema.products.name, `%${search}%`)
      : undefined;

    const orderColumn = {
      name: schema.products.name,
      price: schema.products.price,
      expiration: schema.products.expiration,
      uploadedAt: schema.products.uploadedAt,
    }[sortBy];

    const orderFn = sortOrder === 'asc' ? asc : desc;

    const [rows, [{ total }]] = await Promise.all([
      this.db
        .select()
        .from(schema.products)
        .where(conditions)
        .orderBy(orderFn(orderColumn))
        .limit(limit)
        .offset(offset),
      this.db
        .select({ total: count() })
        .from(schema.products)
        .where(conditions),
    ]);

    return {
      data: rows.map((p) => ({
        id: p.id,
        name: p.name,
        price: Number(p.price),
        expiration: p.expiration,
        exchangeRates: p.exchangeRates,
        uploadedAt: p.uploadedAt,
      })),
      pagination: {
        total: Number(total),
        page,
        limit,
        totalPages: Math.ceil(Number(total) / limit),
      },
    };
  }
}
