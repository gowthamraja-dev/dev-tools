# Stack Research

**Domain:** Single-user personal debt tracking web application (Next.js + FastAPI + MongoDB)
**Researched:** 2026-03-22
**Confidence:** HIGH

## Recommended Stack

### Core Technologies

| Technology | Version | Purpose | Why Recommended | Confidence |
|------------|---------|---------|-----------------|------------|
| Next.js | 16.x LTS (minimum `16.1.5`) | Frontend framework for dashboard/forms/summaries | Project already targets Next.js; App Router + server rendering + route tooling fit data-heavy dashboard UX. `16.1.5` floor aligns with patched guidance after RSC security advisories. | HIGH |
| React | 19.2.x (minimum `19.2.1`) | UI rendering model and component system | Native pair with Next.js 16; React `19.2.1` is a documented fixed line for critical RSC vulnerability. | HIGH |
| FastAPI | 0.135.1 | Backend API layer | Strong validation + typed contracts + high throughput; explicit project constraint prefers FastAPI over Flask. | HIGH |
| MongoDB Server | 8.0 (self-managed LTS baseline), optionally 8.2 for latest minor features | Persistent debt/payment/snapshot storage | For production stability in self-managed setups, 8.0 is the safer baseline; 8.2 is latest minor and includes preview-oriented capabilities. | MEDIUM |
| PyMongo | 4.16.0 | Official MongoDB Python driver | Official driver, good fit with repository pattern and explicit project constraint. | HIGH |

### Supporting Libraries

| Library | Version | Purpose | When to Use | Confidence |
|---------|---------|---------|-------------|------------|
| Pydantic | 2.12.5 | Request/response/domain validation | Use for all API DTOs and financial formula inputs/outputs; avoid ad-hoc dict validation. | HIGH |
| Uvicorn | 0.42.0 | ASGI server for FastAPI | Use for local dev and production process entrypoint (`uvicorn` workers behind reverse proxy). | HIGH |
| @tanstack/react-query | 5.87.1 | Server-state fetching/cache/revalidation | Use when dashboard views have frequent read refresh after mutations (debt/payment updates). | MEDIUM |

### Development Tools

| Tool | Purpose | Notes |
|------|---------|-------|
| Node.js | Frontend runtime | Use `v24 Active LTS` line for production safety; avoid odd/current branch in production. |
| pnpm or npm | JS package management | Use lockfiles in CI; pin exact versions for Next/React security patching discipline. |
| pytest | Backend test runner | Required for formula vectors, month-boundary regressions, and API behavior tests. |
| Ruff | Python lint/format checks | Keep backend codebase consistent with low overhead. |

## Installation

```bash
# Frontend core
npm install next@^16.1.5 react@^19.2.1 react-dom@^19.2.1

# Frontend supporting
npm install @tanstack/react-query@^5.87.1

# Backend core/supporting
python -m pip install fastapi==0.135.1 pymongo==4.16.0 pydantic==2.12.5 uvicorn==0.42.0

# Dev dependencies (examples)
python -m pip install ruff pytest
```

## Alternatives Considered

| Recommended | Alternative | When to Use Alternative |
|-------------|-------------|-------------------------|
| FastAPI | Flask | Use Flask only if team already has heavy Flask operational tooling and minimal typed-contract needs. |
| MongoDB + PyMongo | PostgreSQL + SQLAlchemy | Use PostgreSQL when strict relational constraints and complex joins are a hard requirement from day one. |
| Next.js App Router | Vite + React Router | Use Vite+RR when SSR/RSC and full-stack framework features are unnecessary. |

## What NOT to Use

| Avoid | Why | Use Instead |
|-------|-----|-------------|
| Next.js 13/14 (for new build) | Outside current Active LTS trajectory and older lines had severe RSC advisory churn | Next.js 16.x (patched line, minimum `16.1.5`) |
| React 19.2.0 and earlier vulnerable lines for RSC packages | Security advisories identified critical vulnerabilities in affected lines | React `19.2.1+` |
| Python 3.9 for backend runtime | End-of-life (no security updates after 2025-10-31) | Python 3.12+ (or 3.13/3.14 where validated) |
| Floating-point (`float`) for monetary calculations | Causes cent-level drift and reconciliation errors over time | `Decimal`-based calculation layer in backend formulas |
| Putting debt formulas in frontend components | Creates divergent balances vs backend source of truth | Backend-only formula engine + frontend display only |

## Stack Patterns by Variant

**If deployment is single-user self-managed (v1 default):**
- Use MongoDB 8.0 baseline with PyMongo 4.16.0.
- Because 8.0 is the safer long-term self-managed baseline while keeping stack simple.

**If you need newest MongoDB capabilities in non-critical environments:**
- Use MongoDB 8.2 for evaluation/staging first.
- Because 8.2 is latest minor release but includes preview-oriented capabilities not ideal as first production default.

## Version Compatibility

| Package A | Compatible With | Notes |
|-----------|-----------------|-------|
| `next@16.x` | `react@19.2.x` + `react-dom@19.2.x` | Next 16 launch explicitly references React 19.2; keep both in same line. |
| `fastapi@0.135.1` | `pydantic@2.12.5` | FastAPI package metadata indicates Pydantic v2 ecosystem and Python `>=3.10`. |
| `fastapi@0.135.1` + `uvicorn@0.42.0` | Python `>=3.10` (recommend 3.12+) | Both package metadata require Python >=3.10; pick one runtime target across team/CI. |
| `pymongo@4.16.0` | MongoDB `8.0/8.2` | Official driver line; validate index/query behavior with integration tests. |

## Sources

- Project context: `.planning/PROJECT.md` and existing research artifacts in `.planning/research/`
- Next.js 16 release: https://nextjs.org/blog/next-16
- Next.js support policy (LTS lines): https://nextjs.org/support-policy
- Next.js security advisory (fixed lines incl. 16.0.10): https://nextjs.org/blog/security-update-2025-12-11
- React security advisory (fixed React lines incl. 19.2.1): https://react.dev/blog/2025/12/03/critical-security-vulnerability-in-react-server-components
- React 19.2 release: https://react.dev/blog/2025/10/01/react-19-2
- FastAPI package metadata/releases: https://pypi.org/project/fastapi/
- PyMongo releases: https://pypi.org/project/pymongo/
- Pydantic releases: https://pypi.org/project/pydantic/
- Uvicorn releases: https://pypi.org/project/uvicorn/
- MongoDB 8.2 update: https://www.mongodb.com/products/updates/mongodb-8-2-is-now-available/
- MongoDB 8.1 update (notes 8.0 as long-term self-managed baseline): https://www.mongodb.com/products/updates/mongodb-8-1-server-now-generally-available/
- Node.js release status and LTS lines: https://nodejs.org/en/about/previous-releases
- TanStack React Query package latest line: https://www.npmjs.com/package/@tanstack/react-query
- Python active release lifecycle and EOL status: https://www.python.org/downloads/

---
*Stack research for: Debt Manager (single-user personal debt tracking)*
*Researched: 2026-03-22*
