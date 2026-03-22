---
phase: 01
slug: debt-accounts
status: draft
nyquist_compliant: true
wave_0_complete: false
created: 2026-03-22
---

# Phase 01 - Validation Strategy

Per-phase validation contract for feedback sampling during execution.

## Test Infrastructure

| Property | Value |
|----------|-------|
| Framework | pytest 8.x (backend) + vitest (frontend) |
| Config file | `backend/requirements-dev.txt`, `frontend/vitest.config.ts` |
| Quick run command | `pytest -q backend/tests/api/test_debts_create.py -k "required or monthly"` |
| Full suite command | `pytest -q backend/tests/api/test_debts_create.py backend/tests/api/test_debts_edit.py backend/tests/api/test_debts_archive_restore.py && npm --prefix frontend run test -- --runInBand debt-form debt-archive-view` |
| Estimated quick runtime | 10-30 seconds per targeted verify |
| Estimated full runtime | 60-120 seconds |

## Sampling Rate

- After every task commit: run that task's `<automated>` command.
- After every plan wave: run one backend and/or frontend smoke command for changed surface.
- Before `$gsd-verify-work`: run full suite command above.
- Max feedback latency target: 30 seconds for per-task verify commands.

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Test Type | Automated Command | Path Alignment | Status |
|---------|------|------|-------------|-----------|-------------------|----------------|--------|
| 01-00-01 | 00 | 0 | DEBT-01/02/03 | setup | `pytest -q --collect-only backend/tests/api/test_debts_create.py backend/tests/api/test_debts_edit.py backend/tests/api/test_debts_archive_restore.py` | `backend/tests/api/*` | ⬜ pending |
| 01-00-02 | 00 | 0 | DEBT-01/02/03 | setup | `npm --prefix frontend run test -- --runInBand --passWithNoTests` | `frontend/src/test/*` | ⬜ pending |
| 01-00-03 | 00 | 0 | DEBT-01/02/03 | setup | `rg -n "Max feedback latency|Quick run command|01-00-" .planning/phases/01-debt-accounts/01-VALIDATION.md` | `.planning/phases/01-debt-accounts/01-VALIDATION.md` | ⬜ pending |
| 01-01-01 | 01 | 1 | DEBT-01 | backend unit/integration | `pytest -q backend/tests/api/test_debts_create.py -k "required or monthly"` | `backend/tests/api/test_debts_create.py` | ⬜ pending |
| 01-01-02 | 01 | 1 | DEBT-02 | backend integration | `pytest -q backend/tests/api/test_debts_edit.py -k "version or monthly"` | `backend/tests/api/test_debts_edit.py` | ⬜ pending |
| 01-01-03 | 01 | 1 | DEBT-01/02 | backend regression | `pytest -q backend/tests/api/test_debts_create.py backend/tests/api/test_debts_edit.py` | `backend/tests/api/test_debts_create.py`, `backend/tests/api/test_debts_edit.py` | ⬜ pending |
| 01-02-01 | 02 | 2 | DEBT-03 | backend integration | `pytest -q backend/tests/api/test_debts_archive_restore.py -k "archive or restore"` | `backend/tests/api/test_debts_archive_restore.py` | ⬜ pending |
| 01-02-02 | 02 | 2 | DEBT-03 | backend integration | `pytest -q backend/tests/api/test_debts_archive_restore.py backend/tests/api/test_debts_edit.py -k "archived"` | `backend/tests/api/test_debts_archive_restore.py`, `backend/tests/api/test_debts_edit.py` | ⬜ pending |
| 01-02-03 | 02 | 2 | DEBT-01/02/03 | backend regression | `pytest -q backend/tests/api/test_debts_create.py backend/tests/api/test_debts_edit.py backend/tests/api/test_debts_archive_restore.py` | `backend/tests/api/*` | ⬜ pending |
| 01-03-01 | 03 | 2 | DEBT-01/02 | frontend unit | `npm --prefix frontend run test -- --runInBand debt-form -t "monthly"` | `frontend/src/test/debt-form.test.tsx` | ⬜ pending |
| 01-03-02 | 03 | 2 | DEBT-02 | frontend unit | `npm --prefix frontend run test -- --runInBand debt-form -t "payload"` | `frontend/src/test/debt-form.test.tsx` | ⬜ pending |
| 01-03-03 | 03 | 2 | DEBT-01/02 | frontend regression | `npm --prefix frontend run test -- --runInBand debt-form` | `frontend/src/test/debt-form.test.tsx` | ⬜ pending |
| 01-04-01 | 04 | 3 | DEBT-03 | frontend integration | `npm --prefix frontend run test -- --runInBand debt-archive-view -t "active|archived"` | `frontend/src/test/debt-archive-view.test.tsx` | ⬜ pending |
| 01-04-02 | 04 | 3 | DEBT-03 | frontend integration | `npm --prefix frontend run test -- --runInBand debt-archive-view -t "archive|restore|readonly"` | `frontend/src/test/debt-archive-view.test.tsx` | ⬜ pending |
| 01-04-03 | 04 | 3 | DEBT-01/02/03 | frontend regression | `npm --prefix frontend run test -- --runInBand debt-form debt-archive-view` | `frontend/src/test/debt-form.test.tsx`, `frontend/src/test/debt-archive-view.test.tsx` | ⬜ pending |

Status legend: pending `⬜`, green `✅`, red `❌`, flaky `⚠️`

## Wave 0 Requirements

- [ ] `backend/requirements-dev.txt` includes pytest fixtures dependencies
- [ ] `backend/tests/conftest.py` provides backend app/database fixtures
- [ ] `backend/tests/api/test_debts_create.py` exists
- [ ] `backend/tests/api/test_debts_edit.py` exists
- [ ] `backend/tests/api/test_debts_archive_restore.py` exists
- [ ] `frontend/package.json` exposes non-watch test command
- [ ] `frontend/vitest.config.ts` exists
- [ ] `frontend/src/test/setup.ts` exists

## Nyquist Verify Contract

- Every implementation task in plans `01` through `04` includes `<verify><automated>...</automated></verify>`.
- Sampling continuity rule is satisfied because all implementation tasks have automated verification (greater than or equal to 2 of every 3).
- Verification commands reference consistent paths: `backend/tests/api/*` and `frontend/src/test/*`.

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Archived tab clarity and discoverability | DEBT-03 | UX wording and visual hierarchy are subjective | Archive a debt, confirm it leaves active list, appears in Archived view, and restore action is obvious |
| Validation message clarity for conditional debt fields | DEBT-01 | Message quality is best judged by reading flow | Submit invalid debt type variants and confirm users can identify correction steps quickly |

## Validation Sign-Off

- [x] All implementation tasks have automated verify blocks.
- [x] Sampling continuity satisfied (>=2 of every 3 tasks with automated verify).
- [x] Wave 0 prerequisites are explicitly planned in `01-00-PLAN.md`.
- [x] No watch-mode flags in verification commands.
- [x] Fast-feedback commands target ~30s per task where feasible.
- [x] `nyquist_compliant: true` set in frontmatter.

Approval: pending
