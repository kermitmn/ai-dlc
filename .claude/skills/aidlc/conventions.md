# AI-DLC Conventions

Every AI-DLC phase skill and worker agent MUST follow these conventions. Keywords MUST, SHOULD and
MAY are used as in RFC 2119.

## 1. Work folder

Each unit of work ("feature") lives in one folder at the project root:

```text
.aidlc/<slug>/
  state.json               phase, status, artifact pointers, attempt counters
  00-spec.md               the contract (human-owned)
  context/                 raw sources you add: transcripts, notes, docs, exported pages
  01-research.md           evidence, questions, options, decisions, readiness
  02-plan.md               phases, tasks, test matrix, open questions
  02-plan-critique.md      independent critique of the plan
  03-tests.md              test manifest with live status (written by Verify)
  04-changes.md            build log: what changed, per task, with evidence
  05-verification.md       final verification + acceptance review
```

- `<slug>` is kebab-case, 3–40 chars, derived from the spec title (e.g. `csv-export`).
- Templates for every file live in `templates/` next to this file.
- Locate this skill folder at `.claude/skills/aidlc/` in the project, or `~/.claude/skills/aidlc/`
  if installed globally. Check the project first.

## 2. IDs and traceability

| Prefix | Meaning | Defined in |
| --- | --- | --- |
| `REQ-nn` | Requirement (testable, MUST/SHOULD) | spec |
| `AC-nn` | Acceptance criterion, references REQ | spec |
| `NG-nn` | Non-goal | spec |
| `SRC-nn` | Context source (file, URL, transcript) | research |
| `EV-nn` | Evidence: a fact with a citation to SRC or code path | research |
| `AS-nn` | Assumption: believed, not verified | research |
| `Q-nn` | Question for the human | research / plan |
| `OPT-nn` | Option with trade-offs for an open decision | research |
| `D-nn` | Decision (who decided, when, which OPT) | research / plan |
| `Pnn` / `Pnn-Tnn` | Plan phase / task | plan |
| `TU-nnn` / `TI-nnn` / `TB-nnn` | Unit / integration / browser (QA) test | plan test matrix |
| `CR-nn` | Plan critique finding | critique |
| `VF-nn` | Verification / review finding | verification |

Traceability rules:

- Every `REQ` MUST be covered by at least one plan task AND at least one test.
- Every plan task MUST cite the `REQ`s it serves and the tests that prove it.
- Every test MUST cite the `REQ`/`AC` it proves and the task it gates.
- Every edge case listed in the plan MUST have its own test row.
- A task or test that cites no `REQ` is scope creep and MUST be removed or justified as a `D-nn`.

## 3. Phase gates

| Gate | Condition to pass |
| --- | --- |
| Spec → Research | Spec `status: Ready`: problem, outcome, ≥1 REQ, non-goals filled |
| Research → Plan | Research `readiness: Ready`: no blocking `Q`, every REQ has evidence or an explicit `AS` |
| Plan → Implement | Critique verdict `Pass` (or human override recorded as `D-nn`), plan `status: Approved` by the human, no blocking `Q` |
| Implement → Done | All tests in `03-tests.md` pass in a full run, reviewer outcome `Accept` |

A phase skill MUST check its entry gate first and stop with a clear message if it fails, naming
the command that fixes it.

## 4. Statuses

- Artifact `status`: `Draft` → `Ready` / `Approved` → `Superseded`.
- Task status (checkbox + field): `[ ] Pending`, `[~] In progress`, `[x] Done`, `[!] Blocked`.
  A task MAY be marked `[x]` only when every test mapped to it has passed in a recorded run.
- Test status in `03-tests.md`: `Planned` → `Authored` → `Red` (fails as expected before build)
  → `Green` / `Failing` / `Flaky` / `Blocked`.

## 5. Role boundaries

| Role | May edit source? | May edit tests? | May ask the human? |
| --- | --- | --- | --- |
| Spec / Research / Plan skills | No | No | Yes |
| aidlc-source-analyst, aidlc-plan-critic, aidlc-reviewer | No | No | No (return questions) |
| aidlc-builder | Only files listed in its task | No | No |
| aidlc-test-author | No | Only its one test file/case | No |
| aidlc-test-runner | No | No | No |
| Implement / Verify skills (orchestrators) | Only via workers | Only via workers | Yes |

Workers that hit ambiguity MUST stop and return a `Q` instead of guessing.

## 6. state.json

```json
{
  "slug": "csv-export",
  "title": "CSV export for contacts",
  "phase": "plan",
  "status": "in_progress",
  "updated": "2026-11-22T15:04:00Z",
  "artifacts": {
    "spec": "00-spec.md",
    "research": "01-research.md",
    "plan": "02-plan.md",
    "critique": "02-plan-critique.md",
    "tests": "03-tests.md",
    "changes": "04-changes.md",
    "verification": "05-verification.md"
  },
  "attempts": { "P01-T02": 1 },
  "history": [
    { "at": "2026-11-22T14:00:00Z", "phase": "spec", "event": "status Ready" }
  ]
}
```

Every phase skill MUST update `phase`, `status`, `updated` and append to `history` when it
starts and finishes. `phase` is one of `spec`, `research`, `plan`, `implement`, `verify`, `done`.

## 7. Context hygiene

- Phases communicate only through `.aidlc/<slug>/`. The human MAY `/clear` between phases.
- Phase skills SHOULD dispatch workers for bulky reading so raw sources stay out of the main
  context; the skill keeps the worker's summary.
- Workers receive a self-contained brief: the exact IDs, file paths, and acceptance conditions
  they need. Never "see the plan" without saying which section.

## 8. Proportionality

- Prefer the smallest change that satisfies the spec. No refactors, abstractions, config options
  or dependencies the spec did not ask for.
- A spec that fits in one task with two tests SHOULD get a plan of one task with two tests.
- Out-of-scope ideas go to a `## Follow-ups` list, never into the plan's tasks.

## 9. Retry and stop rules

- A failing test returns to the builder with the runner's evidence. Max **3** build attempts per
  task (`attempts` in state.json); then mark the task `[!] Blocked` and ask the human.
- If a fix requires changing the plan (new file, new task, changed REQ), the Implement skill MUST
  stop, record the deviation in `04-changes.md`, and ask the human before continuing.
- Destructive or externally visible actions (deleting data, pushing, deploying, calling paid
  APIs) always require the human's explicit go-ahead.
