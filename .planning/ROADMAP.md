# Roadmap: Debt Manager

**Created:** 2026-03-22  
**Source Inputs:** `PROJECT.md`, `REQUIREMENTS.md`, `research/SUMMARY.md`  
**Scope:** v1 only

## Phase 1: Debt Accounts

**Requirements mapped:** DEBT-01, DEBT-02, DEBT-03

**Goal:** Deliver full debt record lifecycle for all required debt types while preserving historical monthly tracking integrity.

**Success Criteria:**
- User can create debt records with required fields and any allowed debt type, and the new debt appears in list/detail views.
- User can edit active debt details without mutating previously recorded monthly entries.
- User can archive a debt; archived debts are excluded from active workflows but historical data remains queryable.
- API and UI validations reject incomplete/invalid debt payloads with clear error responses.

## Phase 2: Monthly Tracking

**Requirements mapped:** MNTH-01, MNTH-02, MNTH-03

**Goal:** Enable month-by-month due/paid workflow with aggregate visibility for active debts.

**Success Criteria:**
- User can log monthly due amount for a selected debt and month; value persists after reload.
- User can record paid amounts and set status (paid/partial/unpaid) with correct state reflected in UI.
- Current-month aggregate totals (due, paid, remaining) are visible across active debts and match underlying entries.
- Editing a monthly entry updates totals deterministically without duplicate or orphan records.

## Phase 3: Calculations

**Requirements mapped:** CALC-01, CALC-02, CALC-03

**Goal:** Implement canonical debt balance computations with consistent precision and charge handling.

**Success Criteria:**
- Running balance calculations for interest and non-interest debts match defined formula outputs for representative test vectors.
- Configured foreclosure charges and bank fees are applied in balance computation at the correct periods.
- Decimal precision and rounding policy are consistently enforced so monthly totals reconcile with yearly totals.
- Formula behavior is centralized in backend services and used by all relevant endpoints.

## Phase 4: Dashboard

**Requirements mapped:** DASH-01, DASH-02

**Goal:** Provide a monthly dashboard view across active debts with period filtering.

**Success Criteria:**
- Dashboard lists all active debts for selected month with due, paid, remaining, and status.
- Month/year filter changes update debt rows and totals to the selected period only.
- Dashboard values match API responses and calculation engine outputs for the same period.

## Phase 5: Yearly Reporting

**Requirements mapped:** YEAR-01, YEAR-02

**Goal:** Deliver annual visibility through totals and debt-type groupings.

**Success Criteria:**
- User can view yearly totals for due, paid, and remaining across all debts.
- User can view yearly totals grouped by debt type (interest, non-interest, bank, foreclosure, custom).
- Yearly views reconcile against monthly ledger data for the same year.

## Phase 6: Reliability

**Requirements mapped:** RELY-01, RELY-02

**Goal:** Ensure durable persistence and auditable timestamps for debt and monthly records.

**Success Criteria:**
- Debt and monthly tracking records persist in MongoDB and reload consistently across page refreshes/app restarts.
- Debt and monthly entry records include `created_at` and `updated_at` fields, with `updated_at` changing on modification.
- Read/write flows return consistent data shapes and no timestamp omissions in standard CRUD responses.

## Coverage Validation (v1)

- Total v1 requirements: 15
- Requirements mapped to phases: 15
- Unmapped requirements: 0
- Requirements mapped to more than one phase: 0
- Coverage status: 100% (exactly one phase per requirement)
