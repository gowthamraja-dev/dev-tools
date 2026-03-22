# Phase 1 Research: Debt Accounts

## Scope and Requirement Mapping

Phase 1 must implement debt lifecycle only, covering:
- `DEBT-01`: create debt record with required fields and allowed debt types
- `DEBT-02`: edit active debt without rewriting historical monthly entries
- `DEBT-03`: archive debt instead of deleting history

This research assumes future monthly tracking collection(s) will reference `debt_id` and must remain immutable for closed months.

## Standard Stack

- Frontend: Next.js App Router, TypeScript, React Hook Form + Zod
- Backend: Flask + Blueprints, service layer (`debt_service.py`), Marshmallow or Pydantic for request validation
- Database: MongoDB with PyMongo, explicit indexes/migrations script
- Testing: `pytest` + Flask test client + `mongomock` (unit) + real Mongo test container (integration)

## Architecture Patterns

- Keep debt type-specific data under `type_details` object; keep core fields uniform.
- Use soft lifecycle: `status` (`active|archived`) + `archived_at`/`archived_reason`.
- Never physically delete debt records in v1.
- Use optimistic concurrency on edits with `version` integer (`If-Match` header or body field).
- Preserve history by separating immutable monthly ledger records (future phase) from mutable debt metadata.
- Record edits in append-only `change_log` entries (field name, old/new, timestamp).

## Data Model (MongoDB)

### Collection: `debts`

Recommended document shape:

```json
{
  "_id": "ObjectId",
  "user_id": "single-user-v1",
  "name": "Car Loan",
  "debt_type": "interest|non_interest|bank|foreclosure|custom",
  "custom_type_label": null,
  "principal_amount": "12000.00",
  "currency": "INR",
  "start_date": "2026-01-01",
  "monthly_due_day": 5,
  "expected_monthly_amount": "950.00",
  "notes": "optional",
  "type_details": {
    "apr_percent": "11.50",
    "institution_name": null,
    "account_nickname": null,
    "charge_category": null,
    "base_charge_amount": null
  },
  "status": "active",
  "archived_at": null,
  "archived_reason": null,
  "version": 3,
  "change_log": [
    {
      "changed_at": "2026-03-22T12:33:11Z",
      "changed_fields": ["expected_monthly_amount"],
      "before": {"expected_monthly_amount": "900.00"},
      "after": {"expected_monthly_amount": "950.00"}
    }
  ],
  "created_at": "2026-03-20T10:00:00Z",
  "updated_at": "2026-03-22T12:33:11Z"
}
```

Notes:
- Store money as `Decimal128` in Mongo (convert at API boundary) to avoid float drift.
- `custom_type_label` required only when `debt_type=custom`.
- `change_log` can be capped by count later, but v1 should keep complete log for trust.

### Indexes

- `{ user_id: 1, status: 1, updated_at: -1 }` for active/archived list screens
- `{ user_id: 1, debt_type: 1 }` for filtering
- Optional unique guard: `{ user_id: 1, name: 1, status: 1 }` (if duplicate active names should be blocked)

## API Contract Recommendations

Base path: `/api/v1/debts`

### Create Debt (`DEBT-01`)

- `POST /api/v1/debts`
- Request body:

```json
{
  "name": "Car Loan",
  "debt_type": "interest",
  "principal_amount": "12000.00",
  "start_date": "2026-01-01",
  "monthly_due_day": 5,
  "expected_monthly_amount": "950.00",
  "notes": "optional",
  "type_details": { "apr_percent": "11.50" }
}
```

- Response: `201 Created` + full debt document
- Errors: `400` validation, `409` conflict

### Edit Debt (`DEBT-02`)

- `PATCH /api/v1/debts/{debt_id}`
- Precondition: debt must be `active`
- Request body can include mutable fields only (`name`, `principal_amount`, `start_date`, `monthly_due_day`, `expected_monthly_amount`, `notes`, `type_details`, `custom_type_label`) plus `version`
- Response: `200 OK` + updated debt + incremented `version`
- Errors: `400` validation, `404` not found, `409` version mismatch, `422` archived debt cannot be edited

### Archive Debt (`DEBT-03`)

- `POST /api/v1/debts/{debt_id}/archive`
- Request body:

```json
{ "reason": "Paid off" }
```

- Behavior: set `status=archived`, set `archived_at`, append `change_log`
- Response: `200 OK`
- Errors: `404` not found, `409` already archived

### Restore Debt (Context decision)

- `POST /api/v1/debts/{debt_id}/restore`
- Behavior: set `status=active`, clear `archived_at`/`archived_reason`, append `change_log`
- Response: `200 OK`
- Errors: `404` not found, `409` already active

### List APIs

- `GET /api/v1/debts?status=active|archived`
- `GET /api/v1/debts/{debt_id}`

Return shape should include `status`, `version`, timestamps, and normalized decimal strings.

## Validation Rules (Aligned with Context Decisions)

- Required at create: `name`, `debt_type`, `principal_amount`, `start_date`.
- `debt_type` enum: `interest`, `non_interest`, `bank`, `foreclosure`, `custom`.
- Single currency for v1: currency field hidden or forced backend default.
- `monthly_due_day`: integer 1-28 (safe across months).
- Amount fields: decimal > 0, max precision scale 2 (or 4 if product decides).
- `start_date` cannot be invalid; allow past/future but enforce ISO date.
- `notes` optional with max length (e.g., 1000 chars).
- `type_details` conditional requirements:
  - `interest`: require `apr_percent` (0 to 100).
  - `bank`: require `institution_name`, optional `account_nickname`.
  - `foreclosure`: require `charge_category` and `base_charge_amount`.
  - `custom`: require `custom_type_label`; no extra schema beyond common fields.
- Archive rule: archived debts are not editable.
- Restore rule: restored debt keeps all metadata/history; only lifecycle fields change.

## Validation Architecture

- Frontend validation (Zod): fast UX checks, conditional type-specific fields, form-level messages.
- Backend validation (Marshmallow/Pydantic): source-of-truth enforcement for all payloads.
- Domain/service validation: lifecycle guards (`active` required for edits, archive idempotency checks).
- Persistence validation: Mongo schema guard via collection validator (optional in v1) plus index constraints.
- Error contract: always return `{ code, message, field_errors? }` so Next.js can map errors to inputs.

## Historical Integrity Strategy

- Debt metadata edits are forward-effective only; never update past monthly rows.
- Future monthly collection should keep immutable `period` records with `debt_id`; debt changes do not rewrite those records.
- Closed-month behavior: enforce lock flag in monthly service (future phase), but Phase 1 must avoid designing any API that mutates monthly documents.
- Every edit/archive/restore writes `change_log` entry with timestamp and changed fields.

## Don't Hand-Roll

- Do not implement custom decimal math with floats; use `Decimal`/`Decimal128`.
- Do not build ad hoc validation in route functions; centralize schemas.
- Do not allow generic "delete" endpoint in v1.

## Common Pitfalls

- Allowing archived debts to be editable through a generic patch path.
- Forgetting concurrency/version checks, causing lost updates.
- Storing money as float and introducing rounding drift.
- Omitting change-log entries for archive/restore transitions.
- Coupling debt edits to retroactive monthly recalculation.

## Test Strategy (Focus: Historical Integrity)

### Unit Tests

- Validator tests per debt type conditional rules.
- Service tests for lifecycle transitions: create -> edit -> archive -> restore.
- Concurrency tests: stale `version` update returns `409`.

### API Integration Tests

- `POST /debts` accepts valid payloads for all 5 debt types and rejects invalid variants.
- `PATCH /debts/{id}` updates active debt and appends `change_log`.
- Archive then patch returns `422`/`409` as designed.
- Restore returns debt to active list and keeps prior timestamps/history.

### Historical Integrity Tests

- Seed monthly entry (or stub collection) for prior month, then edit debt principal/start amount; assert monthly entry unchanged.
- Archive debt and verify historical monthly queries still include prior data.
- Validate `change_log` entries are append-only and ordered by timestamp.

### UI Tests (Next.js)

- Form rendering toggles type-specific fields correctly.
- Frontend blocks submit on missing required values and displays backend field errors.
- Active and Archived tabs show correct membership after archive/restore actions.

## Suggested Implementation Sequence

1. Define debt schemas and shared enum/constants in backend and frontend.
2. Implement Mongo repository + indexes + Decimal conversion helpers.
3. Implement Flask routes/services for create/edit/archive/restore/list/get.
4. Add Next.js debt form (create/edit) with conditional fields and status views.
5. Add integration and historical integrity tests before phase signoff.

## Deliverables Checklist for Phase 1

- API endpoints for create/edit/archive/restore/list/get implemented.
- Schema + validation rules enforce DEBT-01/02/03 and context constraints.
- Change log persisted for all mutating actions.
- Tests proving no historical monthly mutation from debt edits.
