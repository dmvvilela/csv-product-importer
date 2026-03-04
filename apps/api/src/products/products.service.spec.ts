// Mock pg-dependent drizzle adapter before any imports resolve it
jest.mock('drizzle-orm/node-postgres', () => ({ NodePostgresDatabase: jest.fn() }))

import { Test, TestingModule } from '@nestjs/testing'
import { ProductsService } from './products.service'
import { DRIZZLE } from '../database/database.module'

// Returns a fluent query chain that is also thenable (awaitable by Promise.all)
function makeChain(result: unknown) {
  // eslint-disable-next-line @typescript-eslint/no-explicit-any
  const chain: any = {}
  for (const m of ['from', 'where', 'orderBy', 'limit', 'offset']) {
    chain[m] = jest.fn().mockReturnValue(chain)
  }
  chain.then = (onFulfilled: (v: unknown) => unknown) => Promise.resolve(result).then(onFulfilled)
  chain.catch = (onRejected: (e: unknown) => unknown) => Promise.resolve(result).catch(onRejected)
  chain.finally = (onFinally: () => void) => Promise.resolve(result).finally(onFinally)
  return chain
}

const mockRows = [
  { id: '1', name: 'Apple', price: '1.50', expiration: '2025-12-01', exchangeRates: {}, uploadedAt: new Date() },
  { id: '2', name: 'Banana', price: '0.99', expiration: '2025-11-01', exchangeRates: {}, uploadedAt: new Date() },
]

function makeDb(totalRows: number) {
  let callCount = 0
  return {
    select: jest.fn().mockImplementation(() => {
      callCount++
      // Odd calls → data query (returns rows), even calls → count query
      return callCount % 2 === 1 ? makeChain(mockRows) : makeChain([{ total: totalRows }])
    }),
  }
}

describe('ProductsService', () => {
  let service: ProductsService

  async function buildService(totalRows: number) {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        ProductsService,
        { provide: DRIZZLE, useValue: makeDb(totalRows) },
      ],
    }).compile()
    return module.get(ProductsService)
  }

  beforeEach(async () => {
    service = await buildService(2)
  })

  it('returns paginated products with correct pagination metadata', async () => {
    const result = await service.findAll({ page: 1, limit: 20 })

    expect(result.data).toHaveLength(2)
    expect(result.pagination).toMatchObject({
      total: 2,
      page: 1,
      limit: 20,
      totalPages: 1,
    })
  })

  it('maps price to a number', async () => {
    const result = await service.findAll({})

    expect(typeof result.data[0].price).toBe('number')
    expect(result.data[0].price).toBe(1.5)
  })

  it('calculates totalPages correctly for multi-page results', async () => {
    // 45 total rows, limit 20 → 3 pages
    service = await buildService(45)

    const result = await service.findAll({ page: 2, limit: 20 })

    expect(result.pagination.totalPages).toBe(3)
    expect(result.pagination.page).toBe(2)
  })
})
