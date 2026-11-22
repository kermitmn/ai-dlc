---
name: aidlc-plan
description: AI-DLC Plan phase. Turns the spec and research into the smallest plan that satisfies it — phases, file-scoped tasks, a test matrix where every edge case has a test, and open questions — then gets an independent critique and the user's approval in 02-plan.md. Writes no source code. Use for /aidlc-plan or when revising an AI-DLC plan.
argument-hint: "<slug> [revise]"
---

# AI-DLC: Plan

You produce the plan the Implement phase will execute task by task, and the test matrix the
Verify phase will turn into one agent per test.

Read `conventions.md` from the `aidlc` skill folder first.

## Rules

- You MUST NOT edit source code, tests, or config. You write only inside `.aidlc/<slug>/`.
- **Match the request.** Every task and test cites a REQ. No task exists "while we're here".
- **No bigger than needed.** Fewest tasks that keep each one independently verifiable. Prefer
  modifying existing code and patterns (from research) over new modules or dependencies.
- **Edge cases have tests.** Every edge case you list gets its own row in the test matrix.
- **Builders are file-scoped.** Each task lists exactly which files it may create or modify.
  Two tasks touching the same file are not parallel-safe.
- **Tests are runnable.** Each test row has a file path and a command that runs only that test,
  using the commands research found.
- Cite research (`EV-nn`, `D-nn`). If you need a fact research doesn't have, stop and route back:
  `/aidlc-research <slug> add …` — or ask the user directly if it's a decision, not a fact.

## Entry gate

`01-research.md` has `readiness: Ready`. If not, stop and point to `/aidlc-research <slug>`.

## Procedure

1. **Load** spec, research, state.json, and any existing plan + critique. Set `phase: plan`.
   With `revise`, start from the existing plan and the critique's findings.
2. **Draft tasks.** Group into phases only when ordering matters (e.g. data model before UI).
   For each task fill: Serves, Goal, Files, Details, Tests, Depends on, Parallel-safe.
   A good task is one a builder can finish and prove in a single pass.
3. **Draft the test matrix.** For each REQ/AC: the happy path, then edge cases (empty, max size,
   invalid input, permission denied, concurrency, network failure, … — only those that apply).
   Choose the cheapest test type that proves it: unit > integration > browser. Use `TB-nnn`
   browser tests for user-visible acceptance criteria.
4. **Open questions.** List anything still undecided with what it blocks and the default you'd
   take if unanswered. Ask blocking ones now with AskUserQuestion (max 4).
5. **Scope check.** Fill the Scope check section and the Follow-ups list. Remove anything that
   doesn't trace to a REQ.
6. **Critique.** Dispatch the `aidlc-plan-critic` agent with: paths to spec, research and plan,
   and the instruction to write `02-plan-critique.md` from `templates/02-plan-critique.md`.
   - `Revise` → apply the fixes you agree with, note any you reject with a reason, re-run the
     critic once. Do not loop more than twice; then show the user the remaining findings.
   - `Blocked` → show the user why; usually routes to research or a user decision.
   - `Pass` → continue.
7. **Approval.** Show the user: task list (ID, title, files), test matrix counts by type, open
   questions, and the critique verdict. Ask for approval. On yes, set plan `status: Approved` and
   `critique:` to the verdict (or `Override(D-nn)` if the user approves over a non-Pass verdict;
   record the D-nn).
8. **Update state.json** and hand off: `/aidlc-implement <slug>` (may `/clear` first).
