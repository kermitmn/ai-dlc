---
slug: <slug>
status: Draft            # Draft | Approved | Superseded
critique: Pending        # Pending | Pass | Revise | Blocked | Override(D-nn)
research: 01-research.md
updated: <YYYY-MM-DD>
---

# Plan: <Title>

## Summary

<!-- What will be built, in 3–5 sentences. Cite D-nn decisions. -->

## Scope check

- REQs in scope: REQ-01, …
- Explicitly not doing (from NG / follow-ups): …
- Size: <n> phases, <n> tasks, <n> tests. Why this is the minimum: …

## Change map

```mermaid
flowchart LR
  P01T01[P01-T01 …] --> P01T02[P01-T02 …]
```

## Phases and tasks

### [ ] P01: <Phase title>

#### [ ] P01-T01: <Task title>

- **Serves:** REQ-01
- **Goal:** <one observable result>
- **Files:** `src/…` (create | modify) — the builder may touch only these
- **Details:** <what to do; reference EV-nn / existing pattern to follow>
- **Tests:** TU-001, TB-001
- **Depends on:** none
- **Parallel-safe:** yes | no (shares files with …)

## Test matrix

<!-- Every edge case gets its own row. Type: unit | integration | browser. -->

| Test | Type | Covers | Gates task | Scenario | Expected | File | Command |
| --- | --- | --- | --- | --- | --- | --- | --- |
| TU-001 | unit | REQ-01 / AC-01 | P01-T01 | happy path | … | `tests/…` | `npm test -- -t "TU-001"` |
| TU-002 | unit | REQ-01 | P01-T01 | edge: empty input | … | | |
| TB-001 | browser | AC-01 | P01-T02 | user does … | sees … | `e2e/…` | `npx playwright test -g "TB-001"` |

## Edge cases

| Edge case | Why it matters | Test |
| --- | --- | --- |
| empty input | | TU-002 |

## Open questions

| ID | Question | Blocks | Default if unanswered |
| --- | --- | --- | --- |
| Q-0n | | P01-T02 | |

## Risks

- 

## Follow-ups (not in this plan)

- 
