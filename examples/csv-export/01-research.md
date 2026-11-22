---
slug: csv-export
status: Ready
readiness: Ready
updated: 2026-11-22
---

# Research: CSV export for contacts

## Summary

- The table pages results 50 at a time via `/api/contacts?q=&page=`; no endpoint returns all rows.
- A server-side streaming export endpoint avoids loading 40k rows in the browser (D-01).
- Excel needs a UTF-8 BOM to read accents correctly (EV-04).
- Vitest and Playwright are already set up.

## Sources

| ID | Type | Location | Analyzed | Notes |
| --- | --- | --- | --- | --- |
| SRC-01 | note | context/kickoff-notes.md | yes | |
| SRC-02 | code | app/contacts/, app/api/contacts/ | yes | |
| SRC-03 | code | tests/, e2e/, package.json | yes | |

## Evidence

| ID | Fact | Citation | Relevant to |
| --- | --- | --- | --- |
| EV-01 | Largest customer has ~40k contacts. | SRC-01 bullet 3 | REQ-05 |
| EV-02 | API pages 50 rows; filter param `q`. | app/api/contacts/route.ts:18 | REQ-02 |
| EV-03 | Table columns defined once in `CONTACT_COLUMNS`. | app/contacts/columns.ts:3 | REQ-03 |
| EV-04 | Excel opens UTF-8 CSV correctly only with a BOM. | SRC-01 bullet 4; known Excel behavior, verified in AS-01 | REQ-04 |
| EV-05 | Query builder `searchContacts(q)` is shared by the API. | lib/contacts.ts:40 | REQ-02 |

## Existing code and patterns

- Build: `npm run build`
- Unit test: `npx vitest run -t "<ID>"`
- Browser/QA test: `npx playwright test -g "<ID>"` (app started by Playwright `webServer`)
- Relevant modules: `lib/contacts.ts`, `app/api/contacts/`, `app/contacts/page.tsx`

## Assumptions

| ID | Assumption | Risk if wrong | How to verify |
| --- | --- | --- | --- |
| AS-01 | A UTF-8 BOM is enough for Excel on Mac and Windows. | Accents garbled | TB-002 opens the file bytes; manual check once in Excel |

## Questions

| ID | Question | Blocking? | Asked | Answer |
| --- | --- | --- | --- | --- |
| Q-01 | Client-side or server-side export? | yes | 2026-11-22 | Server-side (D-01) |

## Options

### OPT-01: Where to build the CSV

| Option | Pros | Cons | Effort |
| --- | --- | --- | --- |
| A — new streaming route `GET /api/contacts/export?q=` | handles 40k rows; API shape unchanged | new route | S |
| B — page through API in the browser | no server work | 800 requests for 40k rows; slow | S |

**Recommendation:** A, because it meets REQ-05 and leaves the mobile API untouched.

## Decisions

| ID | Decision | Option | Decided by | Date |
| --- | --- | --- | --- | --- |
| D-01 | Server-side streaming export route | OPT-01 A | owner | 2026-11-22 |

## Requirement coverage

| REQ | Evidence / assumption | Gaps |
| --- | --- | --- |
| REQ-01 | EV-03 | none |
| REQ-02 | EV-02, EV-05 | none |
| REQ-03 | EV-03 | none |
| REQ-04 | EV-04, AS-01 | none |
| REQ-05 | EV-01, D-01 | none |

## Readiness

- Blocking questions open: none
- Verdict: Ready
