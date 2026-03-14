# CSV Product Importer

Full-stack monorepo application that uploads, processes, and stores CSV product data with live exchange-rate conversions. Built to handle files with 200k+ rows using background job processing.

## Tech Stack

| Layer | Technology |
|-------|------------|
| Monorepo | Turborepo + pnpm workspaces |
| Backend | NestJS + Fastify + Drizzle ORM + PostgreSQL |
| Queue | BullMQ + Redis |
| Web | Next.js 15 + shadcn/ui + TanStack Query + TanStack Table |
| Mobile | Flutter + Riverpod + Freezed + go_router + Dio |

## Features

- **CSV upload** with real-time progress tracking via background job processing (BullMQ)
- **Exchange rates** fetched at upload time and stored alongside each product (7 currencies)
- **Products table** with search, sort, pagination, and currency conversion display
- **Mobile app** with the same functionality, built in Flutter
- Handles edge cases: SQL injection attempts, XSS payloads, Unicode, BOM stripping, missing fields

## Getting Started

See [DEVELOPMENT.md](./DEVELOPMENT.md) for full setup instructions.

```bash
pnpm install
docker-compose up -d
cp .env.example apps/api/.env
cd apps/api && pnpm db:migrate
pnpm dev
```
