# Phase 1: Debt Accounts - Context

**Gathered:** 2026-03-22
**Status:** Ready for planning

<domain>
## Phase Boundary

Deliver debt account CRUD for supported debt types (interest-based, non-interest, bank, foreclosure-related, custom label) while preserving historical monthly tracking integrity. This phase defines how debt records are created, edited, archived, and restored; it does not add monthly tracking workflows from later phases.

</domain>

<decisions>
## Implementation Decisions

### Debt Record Fields
- Enforce a strict baseline required set at creation: name, debt type, principal/amount, and start date.
- Use fixed debt types plus custom type label support.
- Use single currency app-wide in v1.
- Capture monthly due day and expected amount during debt setup.
- Interest-based debts use APR percentage input.
- Bank debts capture institution name plus account nickname.
- Foreclosure debts capture charge category plus base amount.
- Custom debt types use the same standard data model as all other debts.

### Account Status Lifecycle
- Archived debts appear in a separate Archived view/tab.
- Archived debts are viewable and restorable only; no edits allowed while archived.
- Hard delete is not allowed in v1 (archive-only lifecycle).
- Restored debts return to active with existing metadata preserved.

### History Preservation Rules
- Principal/start amount edits do not rewrite past monthly records; history remains immutable and changes apply forward.
- Show a basic change log with timestamps and changed fields.
- Debt term updates are forward-effective from edit date.
- Closed months are locked by default and require explicit unlock before edits.

### Claude's Discretion
- Exact form layout and section order for debt create/edit screens.
- Copy tone and microcopy for validation/help text.
- Exact visual treatment of archive/restore confirmations.

</decisions>

<specifics>
## Specific Ideas

- User emphasized support for mixed debt portfolios in one place: interest debts, non-interest debts, bank debts, foreclosure charges, and custom types.
- User wants fast interaction and practical control as the dominant v1 experience.

</specifics>

<code_context>
## Existing Code Insights

### Reusable Assets
- No existing frontend/backend app assets detected for debt-account flows in current repository.

### Established Patterns
- Project is currently planning-first; implementation patterns for app code are not established yet.

### Integration Points
- New implementation will establish fresh integration points for Next.js UI, Flask API routes, and MongoDB/PyMongo persistence in upcoming planning/execution steps.

</code_context>

<deferred>
## Deferred Ideas

- Fully arbitrary per-debt custom schema was discussed and explicitly deferred as a separate capability/phase to avoid expanding Phase 1 scope.

</deferred>

---
*Phase: 01-debt-accounts*
*Context gathered: 2026-03-22*
