import { Test, TestingModule } from '@nestjs/testing';
import { INestApplication, ValidationPipe } from '@nestjs/common';
import {
  FastifyAdapter,
  NestFastifyApplication,
} from '@nestjs/platform-fastify';
import type { FastifyInstance } from 'fastify';
import request from 'supertest';
import { App } from 'supertest/types';
import { ProductsModule } from '../src/products/products.module';
import { ProductsService } from '../src/products/products.service';

const mockPage = {
  data: [],
  pagination: { page: 1, limit: 20, total: 0, totalPages: 0 },
};

describe('Products API (e2e)', () => {
  let app: INestApplication<App>;

  beforeAll(async () => {
    const moduleFixture: TestingModule = await Test.createTestingModule({
      imports: [ProductsModule],
    })
      .overrideProvider(ProductsService)
      .useValue({ findAll: jest.fn().mockResolvedValue(mockPage) })
      .compile();

    app = moduleFixture.createNestApplication<NestFastifyApplication>(
      new FastifyAdapter(),
    );
    app.setGlobalPrefix('api');
    app.useGlobalPipes(
      new ValidationPipe({ transform: true, whitelist: true }),
    );
    await app.init();
    await (app.getHttpAdapter().getInstance() as FastifyInstance).ready();
  });

  afterAll(() => app.close());

  it('GET /api/products returns paginated response', async () => {
    const res = await request(app.getHttpServer())
      .get('/api/products')
      .expect(200);

    const body = res.body as {
      data: unknown[];
      pagination: { page: number; total: number };
    };
    expect(body.data).toBeInstanceOf(Array);
    expect(typeof body.pagination.page).toBe('number');
    expect(typeof body.pagination.total).toBe('number');
  });

  it('GET /api/products accepts query params', async () => {
    await request(app.getHttpServer())
      .get(
        '/api/products?search=test&sortBy=name&sortOrder=asc&page=1&limit=10',
      )
      .expect(200);
  });

  it('GET /api/products rejects invalid sortBy', async () => {
    await request(app.getHttpServer())
      .get('/api/products?sortBy=invalid_column')
      .expect(400);
  });
});
