# Project Research Summary

**Project:** Debt Manager
**Domain:** Single-user personal debt tracking web application (fintech-lite)
**Researched:** 2026-03-22
**Confidence:** MEDIUM

## Executive Summary

Debt Manager is a single-user debt tracking product focused on reliable monthly control and yearly visibility across mixed debt types (interest, non-interest, bank, foreclosure, custom). Research consistently supports a modular web architecture with a React/Next.js frontend, a Python backend service layer, and MongoDB persistence, with financial correctness treated as the primary quality bar.

The recommended implementation approach is a modular monolith with strict separation of concerns: UI for capture/display, backend domain services for all debt formulas, and repository-layer persistence with indexed ledger data. For this project, stack decisions are anchored to `PROJECT.md`: **Next.js + Flask + MongoDB (PyMongo)**. Architecture and testing patterns from the research remain valid, but backend examples should be translated from FastAPI conventions to Flask blueprints and request validation patterns.

The largest risks are calculation drift, month-boundary/timezone misattribution, mutable financial history, and schema/rounding inconsistency. These are mitigated by a canonical backend formula engine using Decimal, UTC-based ledger handling with explicit reporting timezone rules, effective-dated or event-like history handling, collection validation/indexing, and a reconciliation-focused test suite.

## Key Findings

### Recommended Stack

Research identifies a strong fit for Next.js, Python backend APIs, and MongoDB for this product shape. Frontend requirements (dashboard + forms + summaries) align with Next.js App Router patterns, while backend complexity is in debt formula correctness and ledger consistency rather than distributed scaling. MongoDB fits iterative debt schemas and monthly/yearly aggregation when schema validation and indexes are enforced early.

`PROJECT.md` is authoritative for implementation stack: **Next.js frontend + Flask backend + MongoDB/PyMongo**. FastAPI-specific suggestions in research should be interpreted as transferable backend design guidance (typed DTO boundaries, service/repository layering, test-first formulas), not as stack overrides.

**Core technologies:**
- Next.js (React): Frontend dashboard/forms/summaries — strong fit for data-heavy UI and route organization.
- Flask: Backend API service — explicit project decision; use blueprint-based modular monolith and service/repository boundaries.
- MongoDB + PyMongo: Debt/payment/snapshot persistence — flexible modeling for mixed debt types with proper validation and indexing.

### Expected Features

The MVP must deliver reliable debt CRUD, monthly due/paid tracking, running balance calculations, dashboard totals, and yearly rollups. Research emphasizes that trust in numbers is the central product value, so formula correctness and reconciliation visibility are first-class, not polish work.

**Must have (table stakes):**
- Debt account CRUD across required debt types — users expect complete obligation coverage.
- Monthly due/paid tracking + running balances — core month-by-month workflow.
- Dashboard summary and yearly rollups — immediate control and annual visibility.
- Built-in backend debt formulas — required for consistent totals.

**Should have (competitive):**
- Monthly workflow assistant — next actions for due/overdue/partial debts.
- Exception alerts — anomaly detection on unexpected balance/due changes.
- Improved audit/history views — stronger explainability for financial changes.

**Defer (v2+):**
- Scenario snapshots (what-if modeling) — high complexity.
- Advanced foreclosure modeling beyond baseline support — defer until validated demand.
- Bank integrations and multi-user collaboration — explicitly out of v1 scope.

### Architecture Approach

Use a modular monolith: Next.js UI -> Flask routes/blueprints -> domain services/formula engine -> PyMongo repositories -> MongoDB collections (`debts`, `payments`, `yearly_snapshots`). Keep formula logic backend-only, enforce Decimal + consistent rounding policy, and model ledger periods explicitly to avoid month-boundary defects.

**Major components:**
1. Next.js application — debt input flows, monthly dashboard, yearly summaries.
2. Flask API + domain services — validation, formula execution, period logic, response shaping.
3. MongoDB persistence layer — indexed ledger records, summary snapshots, schema/version controls.

### Critical Pitfalls

1. **Silent calculation drift** — centralize formulas in one backend engine with golden test vectors per debt type.
2. **Month boundary/timezone errors** — store UTC timestamps and apply explicit app/reporting timezone period rules.
3. **Mutable history corruption** — use effective-dated/event-style debt changes; avoid naive overwrite semantics.
4. **Precision/rounding inconsistency** — use Decimal and one rounding policy enforced through contract/reconciliation tests.
5. **Schema/index decay in MongoDB** — enforce schema validation, document versioning, migrations, and compound indexes early.

## Implications for Roadmap

Based on research, suggested phase structure:

### Phase 1: Foundation and Safety Baseline
**Rationale:** Establish safe persistence and secure single-user baseline before feature buildout.
**Delivers:** Flask app skeleton, config/schema validation, Mongo connection/index strategy, auth/session baseline, health checks.
**Addresses:** Debt/account persistence prerequisites and v1 security minimums.
**Avoids:** Mongo schema drift and “single-user means no security” pitfall.

### Phase 2: Domain Model and Formula Core
**Rationale:** Financial correctness is the product’s trust anchor and must precede dashboards.
**Delivers:** Debt/payment domain models, canonical formula engine (Decimal), debt CRUD services/APIs, effective-dated mutation strategy.
**Uses:** Flask service/repository pattern + PyMongo.
**Implements:** Core backend domain and calculation component.

### Phase 3: Monthly Ledger Workflow
**Rationale:** Core user value is month-by-month due/paid control.
**Delivers:** Monthly tracking APIs/UI, period assignment rules, payment workflows, running balance updates.
**Uses:** Next.js UI flows + Flask monthly endpoints.
**Implements:** Ledger workflow component.

### Phase 4: Yearly Summaries and Reconciliation
**Rationale:** Yearly visibility is an active requirement and depends on stable monthly data.
**Delivers:** Yearly rollup APIs/UI, snapshot strategy, reconciliation surfaces.
**Uses:** Mongo aggregation/snapshot patterns.
**Implements:** Summary/reporting component.

### Phase 5: Correctness and Regression Hardening
**Rationale:** Fintech-lite reliability requires systematic verification.
**Delivers:** Golden formula vectors, boundary-date tests, rounding/reconciliation contract tests, integration coverage.

### Phase 6: Operational Readiness
**Rationale:** Prevent data-loss/security regressions before broader real usage.
**Delivers:** Backup/restore drills, observability baseline, deployment guardrails, runbooks.

### Phase Ordering Rationale

- Formula correctness and data model decisions are upstream dependencies for monthly and yearly UX.
- Monthly workflows must stabilize before summary aggregation to prevent compounding errors.
- Security/schema/index baselines are early to avoid expensive retrofits.
- Hardening phase is explicit to catch drift, timezone, and reconciliation regressions before operational rollout.

### Research Flags

Phases likely needing deeper research during planning:
- **Phase 2:** Flask validation approach and formula versioning design need concrete implementation pattern selection.
- **Phase 4:** Snapshot invalidation/recompute strategy needs scale-aware query validation.
- **Phase 6:** Backup/restore and deployment topology details depend on target hosting environment.

Phases with standard patterns (skip research-phase):
- **Phase 1:** Flask app structure, Mongo connection/index bootstrapping, and baseline auth/session patterns are established.
- **Phase 3:** Monthly CRUD + ledger update workflows are conventional once period rules are defined.

## Confidence Assessment

| Area | Confidence | Notes |
|------|------------|-------|
| Stack | HIGH | Frontend/database decisions are clear; backend locked by PROJECT.md (Flask) despite FastAPI references in research artifacts. |
| Features | HIGH | MVP and deferrals are consistent across project requirements and feature research. |
| Architecture | MEDIUM | Architecture is strong, but backend examples originate from FastAPI and need Flask translation choices during planning. |
| Pitfalls | HIGH | Risks are well-known failure modes in ledger-style financial systems and map cleanly to phases. |

**Overall confidence:** MEDIUM-HIGH

### Gaps to Address

- Flask-specific validation/serialization standard: choose and standardize (e.g., Pydantic/Marshmallow/manual pattern) during phase planning.
- Historical mutation model depth: confirm whether effective-dated snapshots are sufficient or full append-only events are required.
- Summary performance thresholds: define SLOs and data-volume assumptions to choose snapshot aggressiveness.

## Sources

### Primary (HIGH confidence)
- `.planning/PROJECT.md` — authoritative scope and stack decision (Next.js + Flask + MongoDB/PyMongo)
- `.planning/research/STACK.md` — stack versions, compatibility, and anti-patterns
- `.planning/research/ARCHITECTURE.md` — architecture patterns, component boundaries, build order
- `.planning/research/PITFALLS.md` — critical risks and prevention mapping
- `.planning/research/FEATURES.md` — MVP and prioritization

### Secondary (MEDIUM confidence)
- FastAPI official docs — backend architectural pattern reference transferable to Flask service layering
- Next.js docs/release notes — frontend architecture and version guidance
- MongoDB docs — schema validation/indexing and aggregation patterns

### Tertiary (LOW confidence)
- Competitor-pattern inference in feature research — directional only, requires validation with user feedback

---
*Research completed: 2026-03-22*
*Ready for roadmap: yes*
