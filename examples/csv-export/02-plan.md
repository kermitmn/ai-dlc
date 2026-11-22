---
slug: csv-export
status: Approved
critique: Pass
research: 01-research.md
updated: 2026-11-22
---

# Plan: CSV export for contacts

## Summary

Add a pure CSV serializer, a streaming export route that reuses `searchContacts(q)` (D-01), and
an Export CSV button on the contacts page that downloads the current filter's results.

## Scope check

- REQs in scope: REQ-01 … REQ-05
- Explicitly not doing: NG-01 scheduled exports, NG-02 column picker
- Size: 2 phases, 3 tasks, 8 tests. Why this is the minimum: one unit each for serializing,
  serving, and triggering; no change to the existing API (constraint).

## Change map

```mermaid
flowchart LR
  T1[P01-T01 toCsv serializer] --> T2[P01-T02 export route] --> T3[P02-T01 Export button]
```

## Phases and tasks

### [ ] P01: Server

#### [ ] P01-T01: CSV serializer

- **Serves:** REQ-03, REQ-04
- **Goal:** `toCsv(rows, columns)` returns RFC 4180 CSV with BOM and header row.
- **Files:** `lib/csv.ts` (create)
- **Details:** Columns from `CONTACT_COLUMNS` (EV-03). Quote fields containing `,` `"` `\n`;
  double embedded quotes; prefix `﻿` (EV-04).
- **Tests:** TU-001, TU-002, TU-003, TU-004
- **Depends on:** none
- **Parallel-safe:** yes

#### [ ] P01-T02: Streaming export route

- **Serves:** REQ-02, REQ-05
- **Goal:** `GET /api/contacts/export?q=` streams all matching contacts as CSV.
- **Files:** `app/api/contacts/export/route.ts` (create)
- **Details:** Use `searchContacts(q)` (EV-05) with a cursor; stream rows through `toCsv`; set
  `Content-Disposition: attachment; filename="contacts.csv"`.
- **Tests:** TI-001, TI-002
- **Depends on:** P01-T01
- **Parallel-safe:** no (depends on T01)

### [ ] P02: UI

#### [ ] P02-T01: Export CSV button

- **Serves:** REQ-01, REQ-02
- **Goal:** Button on contacts page downloads `/api/contacts/export?q=<current search>`.
- **Files:** `app/contacts/page.tsx` (modify)
- **Details:** Follow existing toolbar button pattern; pass current `q`.
- **Tests:** TB-001, TB-002
- **Depends on:** P01-T02
- **Parallel-safe:** no

## Test matrix

| Test | Type | Covers | Gates task | Scenario | Expected | File | Command |
| --- | --- | --- | --- | --- | --- | --- | --- |
| TU-001 | unit | REQ-03 | P01-T01 | 2 rows, 3 columns | BOM + header + 2 lines, column order matches | `lib/csv.test.ts` | `npx vitest run -t "TU-001"` |
| TU-002 | unit | REQ-04 | P01-T01 | edge: value with comma and quotes | `"Smith, Jr. ""Bob"""` | `lib/csv.test.ts` | `npx vitest run -t "TU-002"` |
| TU-003 | unit | REQ-04 | P01-T01 | edge: value with newline; non-ASCII `José` | quoted newline; bytes are UTF-8 | `lib/csv.test.ts` | `npx vitest run -t "TU-003"` |
| TU-004 | unit | REQ-03 | P01-T01 | edge: zero rows | BOM + header only | `lib/csv.test.ts` | `npx vitest run -t "TU-004"` |
| TI-001 | integration | REQ-02 | P01-T02 | 120 contacts match `acme`, 30 don't | 120 data rows, attachment header | `app/api/contacts/export/route.test.ts` | `npx vitest run -t "TI-001"` |
| TI-002 | integration | REQ-05 | P01-T02 | edge: 50,000 seeded contacts | completes < 10 s | `app/api/contacts/export/route.test.ts` | `npx vitest run -t "TI-002"` |
| TB-001 | browser | AC-01 | P02-T01 | search "acme", click Export CSV | download has 120 data rows | `e2e/csv-export.spec.ts` | `npx playwright test -g "TB-001"` |
| TB-002 | browser | AC-02 | P02-T01 | export contacts incl. `Smith, Jr. "Bob"` and `José` | file starts with BOM; both names parse back exactly | `e2e/csv-export.spec.ts` | `npx playwright test -g "TB-002"` |

## Edge cases

| Edge case | Why it matters | Test |
| --- | --- | --- |
| commas / quotes in values | breaks columns in Excel | TU-002 |
| newlines, accents | broken rows, garbled names | TU-003 |
| no matching contacts | must still produce a valid file | TU-004 |
| 50k rows | biggest customer is ~40k (EV-01) | TI-002 |

## Open questions

| ID | Question | Blocks | Default if unanswered |
| --- | --- | --- | --- |
| — | none | | |

## Risks

- AS-01 (BOM sufficient for Excel) — covered by TB-002 plus one manual check.

## Follow-ups (not in this plan)

- Column picker (NG-02), scheduled exports (NG-01).
