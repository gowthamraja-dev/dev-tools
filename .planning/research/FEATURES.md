# Feature Research

**Domain:** Personal debt tracking (single-user web app)
**Researched:** 2026-03-22
**Confidence:** MEDIUM

## Feature Landscape

### Table Stakes (Users Expect These)

Features users assume exist. Missing these = product feels incomplete.

| Feature | Why Expected | Complexity | Notes |
|---------|--------------|------------|-------|
| Debt account CRUD (create/edit/archive) | Users need to maintain a current list of obligations | LOW | Support interest-based, non-interest, bank, foreclosure, and custom debt types |
| Monthly due/paid tracking | Core workflow is month-by-month payment control | MEDIUM | Need per-debt monthly records with paid status, amount paid, and notes |
| Running balance calculation | Users expect remaining balance to update correctly | MEDIUM | Must handle interest vs non-interest formulas and manual adjustments |
| Dashboard summary (due, paid, remaining) | Users expect at-a-glance status before drilling in | MEDIUM | Aggregate across all active debts with period filters |
| Yearly rollup reports | Borrowers need annual visibility for planning/tax/paperwork | MEDIUM | Totals: due, paid, outstanding, plus debt-type breakdown |
| Data persistence and edit history basics | Financial tracking must be reliable and auditable | MEDIUM | Keep timestamps and change metadata to reduce trust issues |

### Differentiators (Competitive Advantage)

Features that set the product apart. Not required, but valuable.

| Feature | Value Proposition | Complexity | Notes |
|---------|-------------------|------------|-------|
| Mixed-debt formula engine | Handles unusual real-world debt structures in one system | HIGH | Configurable calculation rules per debt type with validation |
| Foreclosure-specific charge modeling | Better fit for users with legal/penalty-heavy debt | HIGH | Support grouped charges, fee categories, and timeline-aware totals |
| Monthly workflow assistant (next actions) | Reduces missed obligations and cognitive overhead | MEDIUM | “This month” queue: due soon, overdue, partially paid |
| Scenario snapshots (what-if) | Lets users test payment plans without editing real data | HIGH | Read-only simulation layer based on current balances |
| Exception alerts (anomalies) | Flags unexpected jumps in balances or dues | MEDIUM | Rule-based checks on month-over-month changes |

### Anti-Features (Commonly Requested, Often Problematic)

Features that seem good but create problems.

| Feature | Why Requested | Why Problematic | Alternative |
|---------|---------------|-----------------|-------------|
| Full bank account/API integration in v1 | Automatic syncing sounds convenient | High reliability, security, and support burden; slows core delivery | CSV/manual entry + bulk edit tools in v1 |
| Multi-user collaboration and permissions in v1 | Families may want shared access | Adds auth, roles, conflict resolution, and privacy complexity | Single-user v1; export/share reports as files |
| Real-time live updates everywhere | Feels modern/responsive | Unnecessary infra complexity for monthly workflows | Fast polling or refresh-on-action patterns |
| Automated payoff optimization engine in v1 | Promise of “best strategy” is attractive | Heavy assumptions and edge cases can erode trust early | Clear tracking + manual strategy notes first |

## Feature Dependencies

```
[Debt account CRUD]
    └──requires──> [Data model and validation]
                       └──requires──> [Debt-type schema definitions]

[Monthly due/paid tracking]
    └──requires──> [Debt account CRUD]
    └──requires──> [Transaction/monthly-entry model]

[Running balance calculation]
    └──requires──> [Monthly due/paid tracking]
    └──requires──> [Formula engine]

[Dashboard summary]
    └──requires──> [Running balance calculation]

[Yearly rollup reports]
    └──requires──> [Monthly due/paid tracking]
    └──requires──> [Dashboard summary aggregations]

[Monthly workflow assistant] ──enhances──> [Monthly due/paid tracking]

[Scenario snapshots] ──enhances──> [Running balance calculation]

[Real-time live updates] ──conflicts──> [Lean v1 delivery timeline]
[Multi-user collaboration] ──conflicts──> [Single-user v1 scope]
```

### Dependency Notes

- **Monthly due/paid tracking requires Debt account CRUD:** monthly records must link to existing debt entities.
- **Running balance calculation requires Formula engine:** balances are only trustworthy when debt-type math is consistent and validated.
- **Dashboard summary requires Running balance calculation:** aggregates depend on accurate per-debt balances.
- **Yearly rollup reports require monthly tracking data:** annual views are derived from month-level records.
- **Scenario snapshots enhance Running balance calculation:** simulation reuses the same calculation core with isolated inputs.
- **Multi-user collaboration conflicts with Single-user v1 scope:** role/permission design is orthogonal to current validation goal.

## MVP Definition

### Launch With (v1)

Minimum viable product — what's needed to validate the concept.

- [ ] Debt account CRUD (all required debt types) — foundational object model for everything else
- [ ] Monthly due/paid tracking per debt — core behavior tied to project value
- [ ] Running balance calculation with built-in formulas — required for trustworthy totals
- [ ] Dashboard summary (total due, paid, remaining) — immediate control/visibility
- [ ] Yearly rollup summary — explicit active requirement in PROJECT.md

### Add After Validation (v1.x)

Features to add once core is working.

- [ ] Monthly workflow assistant — add when users confirm missed-payment pain remains high
- [ ] Exception alerts — add when enough historical data exists for meaningful anomaly rules
- [ ] Improved audit trail/history views — add when users need deeper traceability

### Future Consideration (v2+)

Features to defer until product-market fit is established.

- [ ] Scenario snapshots — defer due to simulation complexity and UX risk
- [ ] Foreclosure-specific advanced modeling — defer until foreclosure-heavy users are validated
- [ ] External bank/import integrations — defer until core tracking reliability is proven
- [ ] Multi-user collaboration — defer until single-user retention demonstrates demand

## Feature Prioritization Matrix

| Feature | User Value | Implementation Cost | Priority |
|---------|------------|---------------------|----------|
| Debt account CRUD | HIGH | LOW | P1 |
| Monthly due/paid tracking | HIGH | MEDIUM | P1 |
| Running balance calculation | HIGH | MEDIUM | P1 |
| Dashboard summary | HIGH | MEDIUM | P1 |
| Yearly rollup summary | HIGH | MEDIUM | P1 |
| Monthly workflow assistant | MEDIUM | MEDIUM | P2 |
| Exception alerts | MEDIUM | MEDIUM | P2 |
| Scenario snapshots | MEDIUM | HIGH | P3 |
| Foreclosure-specific advanced modeling | MEDIUM | HIGH | P3 |
| External bank integrations | LOW (for initial users) | HIGH | P3 |

**Priority key:**
- P1: Must have for launch
- P2: Should have, add when possible
- P3: Nice to have, future consideration

## Competitor Feature Analysis

| Feature | Competitor A | Competitor B | Our Approach |
|---------|--------------|--------------|--------------|
| Core debt tracking | Strong for standard loans | Good but budgeting-first | Debt-centric model first, not generic budgeting |
| Debt payoff planning | Often offers payoff calculators | Varies; sometimes basic | Defer optimization; focus on accurate tracking first |
| Account aggregation | Some offer bank sync/import | Some manual-first | Manual + fast entry in v1, integrations later |
| Reporting | Monthly dashboards common | Basic trend views | Monthly + yearly rollups aligned to debt control use case |
| Complex debt types | Limited support for legal/foreclosure nuances | Usually generic categories | Include custom + foreclosure-aware structure from v1 baseline |

## Sources

- PROJECT context: `.planning/PROJECT.md`
- Common feature patterns in personal finance/debt-tracking products (inference-based synthesis)

---
*Feature research for: personal debt tracking*
*Researched: 2026-03-22*
