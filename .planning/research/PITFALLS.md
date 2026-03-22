# Pitfalls Research

**Domain:** Single-user personal debt tracking web app (fintech-lite)
**Researched:** 2026-03-22
**Confidence:** HIGH

## Critical Pitfalls

### Pitfall 1: Silent Calculation Drift Across Debt Types

**What goes wrong:**
Balances diverge from expected values over time because different debt types (interest-bearing, non-interest, foreclosure fees, custom debts) are computed with inconsistent rules.

**Why it happens:**
Teams encode formulas directly in multiple endpoints/UI components instead of one canonical calculation engine with versioned rules.

**How to avoid:**
Define one calculation module in backend, expose deterministic API outputs, and add golden test vectors for each debt type and edge case (rate change, zero payment, overpayment, partial month).

**Warning signs:**
- Same debt shows different remaining balance between detail screen and yearly summary.
- Bug reports mention “off by a small amount” that grows monthly.
- Engineers “hotfix” formulas in controller code instead of shared logic.

**Phase to address:**
Phase 2 (Domain model + calculation engine) and Phase 5 (financial correctness test suite).

---

### Pitfall 2: Month Boundary and Timezone Ledger Errors

**What goes wrong:**
Payments are attributed to wrong month/year buckets, causing incorrect monthly due/paid status and yearly rollups.

**Why it happens:**
Date handling is split across frontend local time and backend server time without a strict ledger period model.

**How to avoid:**
Store all transaction timestamps in UTC, derive reporting periods using explicit borrower timezone setting (or fixed app timezone in v1), and lock month-close rules.

**Warning signs:**
- End-of-month payments appear in next month intermittently.
- Rollups differ when run from different client timezones.
- Manual data correction is needed around month/year boundaries.

**Phase to address:**
Phase 3 (ledger + monthly tracking workflow) and Phase 5 (boundary-date regression tests).

---

### Pitfall 3: Mutable History Corrupts Auditability

**What goes wrong:**
Editing debt parameters retroactively rewrites historical totals, making past monthly records non-reproducible.

**Why it happens:**
Naive CRUD updates overwrite principal/rate/fees without effective dates or event history.

**How to avoid:**
Use append-only debt events (or effective-dated snapshots) for key financial fields; compute month status from historical state valid for that month.

**Warning signs:**
- User edits current rate and prior-year totals change.
- No way to explain why a prior month total changed.
- Backfill scripts repeatedly patch “historical mismatch” bugs.

**Phase to address:**
Phase 2 (data model decisions) and Phase 4 (yearly summary + reconciliation tooling).

---

### Pitfall 4: Precision and Rounding Inconsistency

**What goes wrong:**
Cent-level rounding differences accumulate, especially across interest accrual and yearly aggregation.

**Why it happens:**
Floating-point math in JS/Python and inconsistent rounding points (per transaction vs per month vs per year).

**How to avoid:**
Use Decimal everywhere in backend calculations, define a single rounding policy (currency scale + tie-break rule), and enforce it via contract tests against API responses.

**Warning signs:**
- Yearly totals differ from sum of months by small residuals.
- Frontend “fixes” rounding independently from backend.
- Reconciliation scripts include arbitrary epsilon tolerances.

**Phase to address:**
Phase 2 (calculation core) and Phase 5 (reconciliation tests).

---

### Pitfall 5: Schema-less Mongo Growth Causes Query and Data Quality Decay

**What goes wrong:**
As debt records evolve, missing fields and inconsistent shapes break filters/aggregations and slow dashboard views.

**Why it happens:**
Fast iteration with MongoDB skips JSON schema validation, migration strategy, and index planning.

**How to avoid:**
Add collection-level schema validation, version documents, run explicit migrations, and define indexes for monthly status and yearly summaries from day one.

**Warning signs:**
- New code has many null/exists guards for legacy docs.
- Same API endpoint returns mixed payload shapes.
- Query latency spikes as records increase.

**Phase to address:**
Phase 1 (backend foundation + persistence standards) and Phase 4 (aggregation/index hardening).

---

### Pitfall 6: “Single-user” Misread as “No Security Controls”

**What goes wrong:**
Sensitive debt data is exposed via weak auth/session handling because v1 scope is interpreted as non-sensitive.

**Why it happens:**
Teams defer auth, encryption, and backup protections under MVP pressure.

**How to avoid:**
Implement minimal but real auth, secure session management, encryption in transit, secret hygiene, and backup/restore validation even for single-user deployment.

**Warning signs:**
- Plaintext secrets in repo or `.env` committed.
- API endpoints accessible without session checks.
- No tested recovery path for accidental data loss.

**Phase to address:**
Phase 1 (security baseline) and Phase 6 (operational readiness + backup drills).

## Technical Debt Patterns

| Shortcut | Immediate Benefit | Long-term Cost | When Acceptable |
|----------|-------------------|----------------|-----------------|
| Formula logic in frontend and backend | Faster shipping of screens | Divergent balances, hard debugging | Never |
| No schema validation in Mongo | Rapid iteration | Data drift, brittle queries, migration pain | Only for week-1 spike with cleanup ticket locked |
| Recompute yearly summaries on every request without cache strategy | Simpler implementation | Slow dashboard at moderate history size | Acceptable initially if response SLO and data size limits are explicit |
| Using float for money calculations | Less boilerplate | Financial inaccuracies and reconciliation churn | Never |
| No event history for debt edits | Easy CRUD | Historical reports cannot be trusted | Never |

## Integration Gotchas

| Integration | Common Mistake | Correct Approach |
|-------------|----------------|------------------|
| Next.js -> FastAPI API calls | Trusting client calculations as source of truth | Backend remains canonical for all amounts; client only renders |
| FastAPI -> MongoDB (PyMongo) | No indexes for common filters (`user`, `month`, `status`) | Create compound indexes aligned to query plans; verify with explain |
| Frontend date handling -> backend reporting | Sending local-date strings without timezone context | Send ISO UTC timestamps and explicit reporting timezone metadata |
| Deployment env -> app config | Environment drift between local/stage/prod | Strict config schema + startup validation |

## Performance Traps

| Trap | Symptoms | Prevention | When It Breaks |
|------|----------|------------|----------------|
| N+1 monthly rollup queries per debt | Slow dashboard as debt count rises | Batch aggregation pipelines + precomputed monthly snapshots | ~50 debts x 36+ months history |
| Full historical recomputation after each payment edit | Save action becomes progressively slower | Incremental recompute from affected month onward | Moderate history (2-3 years) with frequent edits |
| Unbounded yearly summary payloads | Large response times and UI jank | Pagination/windowed summaries + server-side filters | 5+ years history with many custom debts |

## Security Mistakes

| Mistake | Risk | Prevention |
|---------|------|------------|
| Treating single-user as no-auth internal tool | Unauthorized debt data access | Require auth/session for every API route except health |
| Logging raw financial payloads | Sensitive data leakage in logs | Structured logging with field redaction |
| Unencrypted backups or no restore test | Permanent data exposure/loss | Encrypted backups and quarterly restore rehearsal |

## UX Pitfalls

| Pitfall | User Impact | Better Approach |
|---------|-------------|-----------------|
| Monthly status not clearly tied to due date and payment date | User cannot tell if they are late or just unpaid | Explicit status model (`due`, `paid`, `late`, `partial`) with date badges |
| Hiding calculation inputs behind derived totals | User distrusts numbers | Show formula inputs and calculation breakdown on demand |
| No reconciliation view between monthly and yearly totals | User doubts yearly summary accuracy | Add reconciliation panel with “sum of months vs yearly total” checks |

## "Looks Done But Isn't" Checklist

- [ ] **Debt creation:** Often missing effective date behavior — verify new debt appears in correct first month only.
- [ ] **Payment entry:** Often missing idempotency and duplicate protection — verify retry-safe create/update flows.
- [ ] **Yearly summary:** Often missing reconciliation — verify yearly totals equal sum of monthly snapshots under same rounding policy.
- [ ] **Debt edit flow:** Often missing historical stability — verify prior closed months remain reproducible unless explicit backfill.
- [ ] **Reporting dates:** Often missing timezone consistency — verify boundary dates in UTC and app timezone tests.
- [ ] **Operations:** Often missing backup restore validation — verify restore runbook actually reconstructs usable data.

## Recovery Strategies

| Pitfall | Recovery Cost | Recovery Steps |
|---------|---------------|----------------|
| Calculation drift in production | HIGH | Freeze formula changes, produce trusted recalculation script with version pinning, backfill snapshots, and publish correction notes |
| Month attribution bugs | MEDIUM | Reprocess affected transactions with corrected timezone rules and regenerate monthly/yearly aggregates |
| Schema inconsistency in Mongo | MEDIUM | Add migration framework, normalize legacy docs, enforce schema validation + indexes |
| Historical mutation issues | HIGH | Introduce event model/effective dating, rebuild historical ledger from events where possible, mark uncertain periods |
| Security baseline gap | HIGH | Rotate credentials, patch auth/session checks, audit access logs, and require forced re-login |

## Pitfall-to-Phase Mapping

| Pitfall | Prevention Phase | Verification |
|---------|------------------|--------------|
| Silent calculation drift | Phase 2 | Golden vectors pass for every debt type and edge case |
| Month boundary/timezone errors | Phase 3 | Boundary-date integration tests pass for month/year cutovers |
| Mutable history corruption | Phase 2 | Historical month snapshots unchanged after current-parameter edits |
| Precision/rounding inconsistency | Phase 5 | Reconciliation tests show zero cent-level unexplained deltas |
| Mongo schema/query decay | Phase 1 | Schema validation active; index checks match critical query plans |
| Single-user security complacency | Phase 1 | Auth required on protected routes; backup restore drill completed |

## Sources

- Domain implementation experience with debt/ledger systems and financial CRUD applications.
- FastAPI and MongoDB operational patterns for schema validation, indexing, and API correctness.
- Common fintech product failure modes: money precision, period boundaries, and auditability gaps.

---
*Pitfalls research for: Debt Manager (single-user debt tracking)*
*Researched: 2026-03-22*
