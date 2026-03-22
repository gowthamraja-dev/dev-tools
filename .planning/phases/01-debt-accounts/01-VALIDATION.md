---
phase: 01
slug: debt-accounts
status: draft
nyquist_compliant: false
wave_0_complete: false
created: 2026-03-22
---

# Phase 01 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | pytest 8.x (backend) + vitest (frontend) |
| **Config file** | none - Wave 0 installs and configures |
| **Quick run command** | `pytest -q` |
| **Full suite command** | `pytest -q && npm test -- --runInBand` |
| **Estimated runtime** | ~120 seconds |

---

## Sampling Rate

- **After every task commit:** Run `pytest -q`
- **After every plan wave:** Run `pytest -q && npm test -- --runInBand`
- **Before `$gsd-verify-work`:** Full suite must be green
- **Max feedback latency:** 120 seconds

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|-----------|-------------------|-------------|--------|
| 01-01-01 | 01 | 0 | DEBT-01 | integration | `pytest -q tests/api/test_debts_create.py` | ❌ W0 | ⬜ pending |
| 01-01-02 | 01 | 0 | DEBT-02 | integration | `pytest -q tests/api/test_debts_edit.py` | ❌ W0 | ⬜ pending |
| 01-01-03 | 01 | 0 | DEBT-03 | integration | `pytest -q tests/api/test_debts_archive_restore.py` | ❌ W0 | ⬜ pending |
| 01-02-01 | 02 | 1 | DEBT-01 | ui | `npm test -- debt-form` | ❌ W0 | ⬜ pending |
| 01-02-02 | 02 | 1 | DEBT-03 | ui | `npm test -- debt-archive-view` | ❌ W0 | ⬜ pending |

*Status: ⬜ pending - ✅ green - ❌ red - ⚠️ flaky*

---

## Wave 0 Requirements

- [ ] `tests/api/test_debts_create.py` - create debt validation and success cases
- [ ] `tests/api/test_debts_edit.py` - active-only edits and history-safe updates
- [ ] `tests/api/test_debts_archive_restore.py` - archive/restore lifecycle and guards
- [ ] `tests/conftest.py` - Flask app and Mongo fixtures
- [ ] `package.json` + test script + vitest setup for Next.js UI tests
- [ ] `requirements-dev.txt` includes pytest/mongomock (or equivalent)

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Archived tab discoverability and clarity | DEBT-03 | UX quality and wording are subjective | Archive one debt, verify it disappears from active list, appears in Archived tab, and restore CTA is clear |
| Error microcopy clarity for conditional fields | DEBT-01 | Message quality is best judged visually | Submit invalid payloads per debt type and confirm field-level guidance is understandable |

---

## Validation Sign-Off

- [ ] All tasks have `<automated>` verify or Wave 0 dependencies
- [ ] Sampling continuity: no 3 consecutive tasks without automated verify
- [ ] Wave 0 covers all MISSING references
- [ ] No watch-mode flags
- [ ] Feedback latency < 120s
- [ ] `nyquist_compliant: true` set in frontmatter

**Approval:** pending
