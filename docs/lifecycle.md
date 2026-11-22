# Lifecycle

```mermaid
flowchart LR
  S[Spec] -->|status Ready| R[Research]
  R -->|readiness Ready| P[Plan]
  P -->|critique Pass + human approval| I[Implement]
  I -->|author tests| V[Verify]
  V -->|Red| I
  I -->|build task| V
  V -->|Green / Failing evidence| I
  I -->|full run + review| Done
  R -.new evidence contradicts plan.-> P
  P -.missing fact.-> R
  I -.plan deviation.-> P
```

Each arrow is a **gate**, defined in
[conventions §3](../.claude/skills/aidlc/conventions.md#3-phase-gates). A phase checks its gate
first and refuses to run if it fails, telling you which command fixes it.

## 1. Spec — `/aidlc-spec <name>`

**You own it.** The skill interviews you and writes `00-spec.md`: problem, outcome, scenarios,
`REQ-nn` requirements, `AC-nn` Given/When/Then acceptance criteria, `NG-nn` non-goals,
constraints, and the list of context sources. Keep it short and testable; this is what every
plan task and every test traces back to.

## 2. Research — `/aidlc-research <slug> [sources…]`

Read-only. Gives the planner facts instead of guesses.

- **Add context any time:** files, transcripts, notes, URLs, or pasted text.
  `/aidlc-research <slug> add ~/Downloads/call.vtt https://vendor.example/docs`
- One `aidlc-source-analyst` agent per source, in parallel, so raw material stays out of your
  main context.
- Output separates **evidence** (cited) from **assumptions** (not verified).
- Asks you clarifying **questions** and proposes **options** with trade-offs and a
  recommendation; your answers become `D-nn` decisions.
- Finds the exact build / unit-test / browser-test commands the plan will need.
- Ends with a readiness verdict.

## 3. Plan — `/aidlc-plan <slug>`

Writes no code. Produces `02-plan.md`:

- **Tasks** grouped in phases, each with the REQs it serves, an explicit **file list** (the only
  files its builder may touch), dependencies, and a parallel-safe flag.
- **Test matrix**: one row per test — unit (`TU`), integration (`TI`), or browser QA (`TB`) —
  with what it covers, the scenario, the expected result, file, and a command that runs only it.
  **Every edge case gets its own row.**
- **Open questions** with what they block and the default if unanswered.
- **Scope check** and Follow-ups — anything not tied to a REQ is removed.

Then `aidlc-plan-critic` reviews it independently (Pass / Revise / Blocked), and **you approve**.

## 4. Implement — `/aidlc-implement <slug>`

The build orchestrator.

1. **Tests first:** calls Verify in `author` mode → one `aidlc-test-author` per test → runs them
   to confirm they're `Red` (fail because the feature is missing).
2. **Build in waves:** tasks with no unmet dependencies and no shared files run in parallel, one
   `aidlc-builder` each, confined to its file list.
3. **Verify after every build:** calls Verify in `run` mode for that wave's tests plus regression
   tests → one `aidlc-test-runner` per test. Failures go back to the builder with evidence, up to
   3 attempts per task.
4. **Finish:** full Verify run, then `aidlc-reviewer` writes the acceptance verdict.

It stops and asks you when a builder needs to go outside the plan.

## 5. Verify — `/aidlc-verify <slug> author|run [scope]`

Usually called by Implement, but you can run it directly (e.g. `run full` before a PR).
Principle: **one agent per test** — the author of a test never wrote the code, and the runner
of a test can't edit anything, so a result can't be rationalized into a pass.

## Resuming and clearing context

All state is in `.aidlc/<slug>/`. You can `/clear` between phases or come back days later;
`/aidlc <slug>` tells you where you are, and `/aidlc-implement` resumes at the first unfinished
task.

## When not to use the full lifecycle

A one-line fix doesn't need a spec. Use AI-DLC when the work has more than one requirement, more
than one file, or real unknowns. For small items, a spec with one REQ and a plan with one task is
fine — the framework is meant to scale down.
