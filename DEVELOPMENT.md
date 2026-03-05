# Development Guide

This document covers how to run the project locally. For the original challenge requirements, see [README.md](./README.md).

## Demo Video

[▶ Watch the walkthrough](https://share.vidyard.com/watch/eRBUvPU4wWeEqJH8WgzSYY)

## Tech Stack

| Layer | Technology |
|-------|------------|
| Monorepo | Turborepo + pnpm workspaces |
| Backend | NestJS + Fastify + Drizzle ORM + PostgreSQL |
| Queue | BullMQ + Redis |
| Web | Next.js 15 + shadcn/ui + TanStack Query + TanStack Table |
| Mobile | Flutter + Riverpod + Freezed + go_router + Dio |

## Project Structure

```
/
├── apps/
│   ├── api/        # NestJS backend (port 3001)
│   ├── web/        # Next.js frontend (port 3000)
│   └── mobile/     # Flutter app
├── packages/       # Shared packages (future use)
├── docker-compose.yml
├── turbo.json
└── pnpm-workspace.yaml
```

## Prerequisites

- Node.js 20+
- pnpm 9+
- Docker + Docker Compose
- Flutter SDK (for mobile)

## Getting Started

### 1. Install dependencies

```bash
pnpm install
```

### 2. Start infrastructure (Postgres + Redis)

```bash
docker-compose up -d
```

> Postgres runs on **port 5433** (to avoid conflicts with a local installation).
> Redis runs on **port 6379**.

### 3. Configure environment

```bash
cp .env.example apps/api/.env
```

The defaults in `.env.example` match the Docker Compose configuration and work out of the box.

### 4. Run database migrations

```bash
cd apps/api
pnpm db:migrate
```

### 5. Start the API

```bash
# from apps/api
pnpm dev
# → http://localhost:3001
```

### 6. Start the web app

```bash
# from apps/web
pnpm dev
# → http://localhost:3000
```

### 7. Run the mobile app

```bash
cd apps/mobile
flutter run
```

---

## Architecture Decisions

### CSV Processing at Scale

Uploading a 200k-row CSV in a single HTTP request would time out. The solution:

1. `POST /api/uploads` saves the file to disk and immediately returns a `jobId`
2. A **BullMQ worker** picks up the job from Redis and processes the CSV in **batches of 1000 rows** using a stream parser (`fast-csv`)
3. The frontend polls `GET /api/uploads/:jobId/status` every 1.5 seconds to show real-time progress
4. Exchange rates are fetched **once per upload** (not per row) and stored as a JSON column alongside each product

This architecture means the HTTP request never blocks, the server stays responsive under load, and jobs survive server restarts (Redis persistence).

### Database Schema

- `products` — stores each row with `exchange_rates` as a `jsonb` column. Indexed on `name`, `price`, `expiration`, and `uploaded_at` for efficient filtering and sorting.
- `upload_jobs` — tracks job lifecycle: `pending → processing → completed/failed`, with row counts for progress calculation.

### Drizzle Migrations

Migrations live in `apps/api/drizzle/`. To create a new migration after changing the schema:

```bash
cd apps/api
pnpm db:generate   # generates SQL migration file
pnpm db:migrate    # applies pending migrations
pnpm db:studio     # opens Drizzle Studio (visual DB browser)
```

### CSV Input Hardening

The provided `data.csv` contains intentional edge cases. Here's what we found and how it's handled:

| # | Gotcha | Example | How we handle it |
|---|--------|---------|-----------------|
| 56 rows | Unicode — Arabic, emoji, Japanese, math symbols | `ثم نفس`, `😍`, `社會科學院` | Stored as-is — Postgres `text` is UTF-8, React escapes output |
| 7 rows | **SQL injection via semicolons in name** | `"Lemonade #(1;DROP TABLE users)"` | `fast-csv` with `quote: '"'` correctly parses quoted fields; Drizzle uses parameterised queries so SQL is never interpolated |
| 3 rows | XSS injection in name | `<img src=x onerror=alert('hi') />` | Stored as raw text; React/Flutter never use `dangerouslySetInnerHTML` so the string is always escaped on render |
| 2 rows | Shell injection in name | `#(/dev/null; touch /tmp/blns.fail; echo)` | Names are never passed to a shell — Drizzle ORM only, no `exec` or `spawn` |
| ~10 rows | Missing price | `;;1/12/2023` | `parseFloat` returns `NaN` → row skipped with warning log |
| ~10 rows | Missing expiration | `$130.87;` | `parseDate` returns `null` → row skipped with warning log |
| 1 row | UTF-8 BOM at file start | `\xEF\xBB\xBF` before header | Stripped by a Transform stream before the CSV parser sees it |
| 1 row | RTL/invisible control characters in name | `‫`, `⁠` | Control characters (`\u0000–\u001F`, `\u007F`) stripped during sanitisation; visible Unicode kept |

> **Skipped rows are logged** at `WARN` level on the API with the raw row content, so nothing fails silently.

---

## Testing

### Run API unit tests

```bash
cd apps/api
pnpm test          # run once
pnpm test:watch    # watch mode
pnpm test:cov      # with coverage report
```

**What's covered:**

| Suite | What it tests |
|-------|--------------|
| `bom-stripper.spec.ts` | BOM stripping, passthrough when no BOM, single-strip guarantee, empty stream |
| `products.service.spec.ts` | Pagination metadata, price coercion to `number`, multi-page `totalPages` calculation |

> The BOM tests were particularly motivated by the `data.csv` gotcha — Excel exports prepend a UTF-8 BOM that breaks header parsing without this transform.

---

## Improvement Opportunities

The following are known areas for improvement that are out of scope for this coding challenge but would be addressed in a production system.

### Security
- **Authentication & authorisation** — the API is currently open; a production system would add JWT/API-key middleware so only authenticated users can upload or query products.
- **Rate limiting** — the upload endpoint has no per-IP throttle; a burst of requests could flood the Redis queue. Libraries like `@nestjs/throttler` would mitigate this.
- **SSL certificate pinning** (mobile) — the Dio HTTP client accepts any certificate. Production mobile apps should pin the server certificate to prevent MITM attacks.

### Real-time progress
- **WebSocket / Server-Sent Events** — upload progress is currently delivered via client polling every 1.5 s. Replacing this with SSE or a WebSocket channel would halve latency and eliminate unnecessary requests.

### Scalability & performance
- **Horizontal worker scaling** — BullMQ supports multiple concurrent workers; running several API instances with a shared Redis would allow parallel CSV processing.
- **Configurable batch size** — the 1 000-row insert batch is a reasonable default but could be tuned (e.g. 5 000) for databases with higher connection pool limits.
- **Load testing at 200 k rows** — the architecture is designed for this scale but no automated benchmark exists yet. A tool like k6 or Artillery would validate the claim.

### Observability
- **Structured logging** — shipping logs to a service like Datadog or Loki would enable alerting on upload failure rates and slow queries.
- **Error tracking** — integrating Sentry on the API, web, and mobile would surface unhandled exceptions in production.

### Developer experience
- **End-to-end tests** — Playwright tests for the web upload flow and `integration_test` for the mobile app would catch regressions across all three layers.
- **CI pipeline** — a GitHub Actions workflow running `pnpm lint`, `pnpm test`, and `pnpm test:e2e` on every pull request would enforce quality gates automatically.
- **Offline support** (mobile) — queuing uploads when the device is offline and retrying on reconnection would improve reliability in low-connectivity environments.

---

## API Reference

### Upload CSV
```
POST /api/uploads
Content-Type: multipart/form-data
Body: file (CSV)

→ 202 { jobId: string, message: string }
```

### Check upload progress
```
GET /api/uploads/:jobId/status

→ 200 { jobId, status, progress, totalRows, processedRows, ... }
```

### List products
```
GET /api/products?search=&sortBy=name&sortOrder=asc&page=1&limit=20

sortBy: name | price | expiration | uploadedAt
sortOrder: asc | desc

→ 200 { data: Product[], pagination: { total, page, limit, totalPages } }
```
