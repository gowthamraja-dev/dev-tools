# Architecture Research

**Domain:** Single-user personal debt tracking web application (fintech-lite)
**Researched:** 2026-03-22
**Confidence:** HIGH

## Standard Architecture

### System Overview

```text
┌───────────────────────────────────────────────────────────────────────────┐
│                         Presentation Layer (Next.js)                     │
├───────────────────────────────────────────────────────────────────────────┤
│  ┌──────────────────┐  ┌──────────────────┐  ┌────────────────────────┐  │
│  │ Dashboard Views  │  │ Debt Forms       │  │ Yearly Summary Views   │  │
│  └────────┬─────────┘  └────────┬─────────┘  └───────────┬────────────┘  │
│           │                     │                        │               │
├───────────┴─────────────────────┴────────────────────────┴───────────────┤
│                    Application Layer (FastAPI Monolith)                  │
├───────────────────────────────────────────────────────────────────────────┤
│  ┌──────────────────┐  ┌──────────────────┐  ┌────────────────────────┐  │
│  │ Debt API Routes  │  │ Payment Routes   │  │ Summary Routes         │  │
│  └────────┬─────────┘  └────────┬─────────┘  └───────────┬────────────┘  │
│           │                     │                        │               │
│  ┌────────┴─────────────────────┴────────────────────────┴────────────┐  │
│  │ Domain Services + Formula Engine + Validation + Repository Layer    │  │
│  └──────────────────────────────────────────────────────────────────────┘  │
├───────────────────────────────────────────────────────────────────────────┤
│                           Data Layer (MongoDB)                           │
├───────────────────────────────────────────────────────────────────────────┤
│  ┌──────────────────┐  ┌──────────────────┐  ┌────────────────────────┐  │
│  │ debts collection │  │ payments collection│ │ yearly_snapshots       │  │
│  └──────────────────┘  └──────────────────┘  └────────────────────────┘  │
└───────────────────────────────────────────────────────────────────────────┘
```

### Component Responsibilities

| Component | Responsibility | Typical Implementation |
|-----------|----------------|------------------------|
| Next.js UI | Capture debt/payment inputs and render monthly/yearly status | App Router pages, server/client components, typed API client |
| FastAPI Routes | HTTP contract, request parsing, response shaping | Routers per domain (`debts`, `payments`, `summaries`) |
| Domain Services | Business rules for due/paid logic, balance roll-forward, debt formulas | Pure Python service layer called by routes |
| Formula Engine | Compute interest/non-interest debt amounts consistently | Versioned formula functions with unit tests |
| Repository Layer | Encapsulate Mongo queries and indexes | PyMongo repositories per aggregate |
| MongoDB | Persistent debt ledger and payment history | Collections with compound indexes on debt id + period |

## Recommended Project Structure

```text
frontend/
├── app/                    # Next.js routes and layouts
│   ├── dashboard/          # Monthly debt tracking UI
│   ├── debts/              # Create/edit debt entries
│   └── summaries/          # Yearly rollups and reports
├── components/             # Reusable UI primitives and domain widgets
├── lib/
│   ├── api-client/         # Typed HTTP client for FastAPI
│   └── formatters/         # Currency/date transforms
└── types/                  # Shared frontend DTO types

backend/
├── app/
│   ├── main.py             # FastAPI bootstrap
│   ├── api/                # Route modules
│   ├── services/           # Domain logic and formula orchestration
│   ├── formulas/           # Debt computation formulas
│   ├── repositories/       # Mongo access layer
│   ├── models/             # Pydantic request/response/domain models
│   └── core/               # Config, DB connection, error mapping
├── tests/
│   ├── unit/               # Formula/service tests
│   ├── integration/        # API + Mongo integration tests
│   └── contract/           # API contract tests against frontend DTOs
└── scripts/                # Seed data and maintenance jobs

.planning/
└── research/               # Architecture/domain research artifacts
```

### Structure Rationale

- **frontend/** keeps UI iteration independent from backend release cadence.
- **backend/app/services + formulas/** separates business rules from transport/database concerns, reducing regression risk for financial calculations.
- **backend/repositories/** centralizes Mongo usage so indexing/query changes do not leak into route handlers.
- **tests/** split by test type to enforce quick feedback for formulas and slower confidence checks for API/data flow.

## Architectural Patterns

### Pattern 1: Modular Monolith with Domain Slices

**What:** One deployable FastAPI service split internally by domain modules.
**When to use:** Early-stage single-user product with evolving requirements.
**Trade-offs:** Fast delivery and low ops overhead; weaker independent scaling than microservices.

**Example:**
```python
# backend/app/api/debts.py
@router.post("/debts")
def create_debt(payload: DebtCreate, service: DebtService = Depends(get_debt_service)):
    return service.create_debt(payload)
```

### Pattern 2: Service + Repository Separation

**What:** Routes call services; services call repositories.
**When to use:** Any flow with non-trivial debt formula or period roll-forward rules.
**Trade-offs:** More files/abstractions; clearer logic ownership and easier testing.

**Example:**
```python
# backend/app/services/payment_service.py
def record_payment(cmd: RecordPaymentCommand) -> PaymentResult:
    debt = debt_repo.get(cmd.debt_id)
    updated = formula_engine.apply_payment(debt, cmd.amount, cmd.month)
    debt_repo.save(updated)
    payment_repo.insert(cmd)
    return PaymentResult.from_domain(updated)
```

### Pattern 3: Snapshot + Recompute Hybrid Summaries

**What:** Keep transaction-level history as source of truth; cache yearly summaries for speed.
**When to use:** Monthly updates with frequent yearly dashboard reads.
**Trade-offs:** Snapshot invalidation logic required; significantly faster summary rendering.

## Data Flow

### Request Flow

```text
[User updates monthly payment]
    ↓
[Next.js Form Submit]
    ↓
[API Client POST /payments]
    ↓
[FastAPI Route]
    ↓
[Payment Service]
    ↓
[Formula Engine: apply payment + interest rules]
    ↓
[Mongo Repositories: write payment + update debt balance]
    ↓
[Optional Summary Snapshot Refresh]
    ↓
[Response DTO]
    ↓
[UI refreshes debt row + yearly totals]
```

### State Management

```text
[Server state in FastAPI + Mongo]
    ↓
[Next.js fetch/cache layer]
    ↓
[Page Components]
    ↓
[Mutations: create debt / record payment / edit debt]
    ↓
[Cache revalidation + rerender]
```

### Key Data Flows

1. **Debt Creation Flow:** UI debt form -> `POST /debts` -> validate debt type and formula config -> persist debt baseline -> return normalized debt object.
2. **Monthly Tracking Flow:** UI monthly paid/due action -> `POST /payments` -> recompute running balance + month status -> persist payment and balance state -> return updated debt projection.
3. **Yearly Summary Flow:** Dashboard requests yearly totals -> summary service reads snapshot or aggregates from payments/debts -> return totals by debt type and overall remaining balance.

## Build Order

1. **Define domain model and API contracts:** debt types, payment events, monthly status, yearly summary DTOs.
2. **Implement backend core skeleton:** FastAPI app setup, config, Mongo connection, health endpoint.
3. **Implement formula engine with tests first:** interest/non-interest computations and roll-forward rules.
4. **Implement repositories and indexes:** debts/payments/yearly snapshots with deterministic query patterns.
5. **Implement debt and payment APIs:** route -> service -> repository integration.
6. **Implement yearly summary API:** aggregation + snapshot refresh strategy.
7. **Build Next.js debt management UI:** create/edit debts and debt listing.
8. **Build monthly tracking dashboard UI:** due/paid updates and live balances.
9. **Build yearly summary UI:** annual totals and remaining balances.
10. **Hardening phase:** contract tests, integration tests, seed scripts, error handling, deployment config.

## Scaling Considerations

| Scale | Architecture Adjustments |
|-------|--------------------------|
| 0-1k users | Single FastAPI instance + single Mongo replica set is sufficient; optimize correctness first. |
| 1k-100k users | Add read indexes, cache summary endpoints, split frontend/backend deployment and enable horizontal API scaling. |
| 100k+ users | Partition debt/payment data by user/account key, introduce async jobs for heavy summary recompute, consider service extraction for reporting. |

### Scaling Priorities

1. **First bottleneck:** Yearly aggregate queries; fix with targeted indexes + snapshot cache.
2. **Second bottleneck:** Write contention on high-frequency payment updates; fix with idempotent writes, optimistic concurrency, and queue-backed recompute jobs.

## Anti-Patterns

### Anti-Pattern 1: Formula Logic in UI

**What people do:** Compute balances/interest in React components.
**Why it's wrong:** Diverges from backend truth and causes inconsistent financial results.
**Do this instead:** Keep all debt math in backend formula engine; UI displays returned values.

### Anti-Pattern 2: Mixing DB Calls in Route Handlers

**What people do:** Put query/update logic directly inside FastAPI endpoints.
**Why it's wrong:** Duplicates logic, complicates testing, and makes formula changes risky.
**Do this instead:** Keep route handlers thin; call services and repositories only through defined interfaces.

## Integration Points

### External Services

| Service | Integration Pattern | Notes |
|---------|---------------------|-------|
| MongoDB | Native PyMongo driver | Use connection pooling and explicit indexes during startup migration step. |
| Optional observability (Sentry/OpenTelemetry) | Middleware + SDK instrumentation | Add after core flows are stable; avoid blocking v1 delivery. |

### Internal Boundaries

| Boundary | Communication | Notes |
|----------|---------------|-------|
| Next.js frontend <-> FastAPI backend | REST/JSON over HTTPS | Version DTOs to avoid breaking UI on formula changes. |
| FastAPI routes <-> services | In-process Python calls | Maintain pure business logic in services for testability. |
| Services <-> repositories | In-process interface calls | Keep Mongo-specific query details inside repository modules. |

## Sources

- Project context in `.planning/PROJECT.md`
- FastAPI documentation: https://fastapi.tiangolo.com/
- Next.js documentation: https://nextjs.org/docs
- MongoDB data modeling and indexing docs: https://www.mongodb.com/docs/

---
*Architecture research for: Debt Manager (single-user debt tracking)*
*Researched: 2026-03-22*
