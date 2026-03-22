# Requirements: Debt Manager

**Defined:** 2026-03-22
**Core Value:** A borrower can reliably control all debts month by month from one dashboard without missing obligations.

## v1 Requirements

Requirements for initial release. Each maps to roadmap phases.

### Debt Accounts

- [ ] **DEBT-01**: User can create a debt record with debt type (interest-based, non-interest, bank, foreclosure-related, or custom), principal/amount, start date, and notes.
- [ ] **DEBT-02**: User can edit active debt details while preserving historical monthly entries.
- [ ] **DEBT-03**: User can archive a debt without deleting past payment/balance history.

### Monthly Tracking

- [ ] **MNTH-01**: User can log monthly due amount per debt for a selected month.
- [ ] **MNTH-02**: User can record monthly paid amount per debt and mark due status (paid/partial/unpaid).
- [ ] **MNTH-03**: User can view current month totals for due, paid, and remaining across all active debts.

### Calculations

- [ ] **CALC-01**: System calculates running balance per debt using built-in formulas for interest-based and non-interest debts.
- [ ] **CALC-02**: System applies foreclosure-related charges and bank debt fees in balance calculations when configured on debt records.
- [ ] **CALC-03**: System uses consistent decimal precision/rounding so monthly and yearly totals reconcile.

### Dashboard

- [ ] **DASH-01**: User can view a dashboard showing all active debts with due amount, paid amount, remaining balance, and status for the selected month.
- [ ] **DASH-02**: User can filter dashboard by month and year.

### Yearly Reporting

- [ ] **YEAR-01**: User can view yearly totals of due, paid, and remaining balances.
- [ ] **YEAR-02**: User can view yearly totals grouped by debt type.

### Reliability

- [ ] **RELY-01**: System persists all debt and monthly tracking data in MongoDB and returns it consistently after page reload.
- [ ] **RELY-02**: System records created/updated timestamps for debts and monthly entries.

## v2 Requirements

Deferred to future release. Tracked but not in current roadmap.

### Guidance and Automation

- **GUID-01**: User receives monthly workflow guidance (due soon, overdue, partial payment next actions).
- **GUID-02**: System flags anomalous changes in due amounts or balances month-over-month.

### Advanced Modeling

- **ADVM-01**: User can run what-if payment scenarios without modifying actual records.
- **ADVM-02**: System supports advanced foreclosure modeling for legal/penalty timelines beyond baseline charges.

## Out of Scope

Explicitly excluded. Documented to prevent scope creep.

| Feature | Reason |
|---------|--------|
| Multi-user accounts and role permissions | v1 is intentionally single-user for faster delivery of core debt tracking |
| Bank/API integrations and automatic statement sync | High reliability/security complexity; manual entry supports faster v1 validation |
| Automated payoff optimization engine | Deferred until core tracking trust and usage are validated |

## Traceability

Which phases cover which requirements. Updated during roadmap creation.

| Requirement | Phase | Status |
|-------------|-------|--------|
| DEBT-01 | TBD | Pending |
| DEBT-02 | TBD | Pending |
| DEBT-03 | TBD | Pending |
| MNTH-01 | TBD | Pending |
| MNTH-02 | TBD | Pending |
| MNTH-03 | TBD | Pending |
| CALC-01 | TBD | Pending |
| CALC-02 | TBD | Pending |
| CALC-03 | TBD | Pending |
| DASH-01 | TBD | Pending |
| DASH-02 | TBD | Pending |
| YEAR-01 | TBD | Pending |
| YEAR-02 | TBD | Pending |
| RELY-01 | TBD | Pending |
| RELY-02 | TBD | Pending |

**Coverage:**
- v1 requirements: 15 total
- Mapped to phases: 0
- Unmapped: 15 ⚠️

---
*Requirements defined: 2026-03-22*
*Last updated: 2026-03-22 after initial definition*
