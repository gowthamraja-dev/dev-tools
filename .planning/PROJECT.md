# Debt Manager

## What This Is

Debt Manager is a single-user web application for individual borrowers to track all personal debts in one place. It supports both interest-based and non-interest debts, including bank loans, foreclosure-related charges, and custom debt entries. The app prioritizes fast monthly tracking with yearly rollups so users always know what is due, what is paid, and what remains.

## Core Value

A borrower can reliably control all debts month by month from one dashboard without missing obligations.

## Requirements

### Validated

(None yet — ship to validate)

### Active

- [ ] User can add and manage multiple debt types, including interest-based debts, non-interest debts, bank debts, and foreclosure-related charges.
- [ ] User can track monthly due/paid status and running balances for each debt.
- [ ] User can view yearly summaries of debt totals, payments, and remaining balances.
- [ ] System computes debt amounts with built-in formulas for standard debt/interest handling.

### Out of Scope

- Multi-user collaboration and team permissions — v1 is intentionally single-user to reduce complexity.
- External bank integrations/imports — deferred to keep v1 focused on reliable core tracking.

## Context

The project targets people managing complex personal debt portfolios that mix standard loans and custom obligations. The priority is practical control and visibility over debt status rather than advanced optimization in v1. The intended implementation stack is Next.js (React) frontend, FastAPI backend, and MongoDB via PyMongo.

## Constraints

- **Tech stack**: Next.js frontend + FastAPI backend + MongoDB/PyMongo — Explicit implementation preference.
- **Scope**: Single-user product for v1 — Keeps architecture and UX focused on core debt tracking.
- **Performance**: Fast API interactions for debt updates and views — Frequent monthly updates need responsive flows.

## Key Decisions

| Decision | Rationale | Outcome |
|----------|-----------|---------|
| Use FastAPI (not Flask) for backend | Better alignment with modern async API patterns and validation for this project | — Pending |
| Prioritize debt tracking over payoff optimization in v1 | Core user need is dependable tracking before advanced planning features | — Pending |
| Build as single-user in v1 | Reduces auth/permissions complexity and accelerates delivery of core value | — Pending |
| Use built-in calculation formulas for debt handling | Keeps monthly tracking consistent and reduces manual errors | — Pending |

---
*Last updated: 2026-03-22 after initialization*
