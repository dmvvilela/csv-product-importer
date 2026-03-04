# CLAUDE.md

Project context for Claude Code. Read this before making any changes.

## What this project is

Full-stack monorepo for a Flatirons coding test. Uploads and processes CSV product data with live exchange rates. See `README.md` for original requirements and `DEVELOPMENT.md` for setup instructions.

## Tech Stack

- **Monorepo**: Turborepo + pnpm workspaces
- **Backend** (`apps/api`): NestJS + Fastify + Drizzle ORM + PostgreSQL + BullMQ + Redis
- **Web** (`apps/web`): Next.js 15 + shadcn/ui + TanStack Query + TanStack Table
- **Mobile** (`apps/mobile`): Flutter + Riverpod (codegen) + Freezed + go_router + Dio

## Package management rules

- **Always add packages via CLI**, never hardcode versions manually
  - Node: `pnpm add <package>` (from the relevant app directory)
  - Flutter: `flutter pub add <package>`
- Run `pnpm install` from the repo root after changes to keep the lockfile in sync
- Never create nested `pnpm-workspace.yaml` or `pnpm-lock.yaml` inside app directories

## Database rules

- ORM is **Drizzle** — not Prisma, not TypeORM
- Schema lives in `apps/api/src/database/schema.ts`
- **Never use `db:push`** — always use the migration workflow:
  1. `pnpm db:generate` — generates SQL in `apps/api/drizzle/`
  2. `pnpm db:migrate` — applies pending migrations
- Drizzle provider is injected via the `DRIZZLE` symbol (see `database.module.ts`)

## Git conventions

- Branch: `feat/fullstack-csv-products`
- Conventional commits scoped by app: `feat(api):`, `feat(web):`, `feat(mobile):`, `chore:`, `fix:`
- Commit at the end of each meaningful task — not after every file

## Flutter conventions

- Feature-first folder structure: `lib/features/<feature>/{data,domain,presentation}`
- State: Riverpod with `riverpod_annotation` codegen (`@riverpod`, `@Riverpod(keepAlive:)`)
- Models and state unions: `freezed` + `json_serializable`
- After adding new providers or freezed models, **always run codegen**:
  ```bash
  dart run build_runner build --delete-conflicting-outputs
  ```

## Infrastructure

- Postgres runs on **port 5433** (not 5432) to avoid conflict with local installations
- Redis runs on port 6379
- Start both: `docker-compose up -d` from repo root
- `.env` for `apps/api` is gitignored — copy from `.env.example`

## Key file locations

| What | Where |
|------|-------|
| Drizzle schema | `apps/api/src/database/schema.ts` |
| Drizzle migrations | `apps/api/drizzle/` |
| BullMQ processor | `apps/api/src/uploads/csv-processing.processor.ts` |
| Exchange rates service | `apps/api/src/uploads/exchange-rates.service.ts` |
| Upload hook (web) | `apps/web/src/hooks/use-upload.ts` |
| Products table (web) | `apps/web/src/components/products/products-table.tsx` |
| Flutter router | `apps/mobile/lib/core/router/app_router.dart` |
| Flutter upload notifier | `apps/mobile/lib/features/upload/presentation/providers/upload_notifier.dart` |
