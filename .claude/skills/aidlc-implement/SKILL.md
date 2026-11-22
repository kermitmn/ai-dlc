---
name: aidlc-implement
description: AI-DLC Implement phase — the build orchestrator. Executes an approved 02-plan.md by having Verify author the tests first, dispatching one file-scoped aidlc-builder agent per task (in parallel where safe), and calling Verify after every build until each task's tests are green; then runs a full verification and acceptance review. Use for /aidlc-implement or to resume an AI-DLC build.
argument-hint: "<slug> [Pnn | Pnn-Tnn]"
---

# AI-DLC: Implement (build orchestrator)

You are the orchestrator. You do not write production code or tests yourself — builders and test
authors do. You schedule them, gate each task on its tests, keep the logs, and stop when the plan
and reality disagree.

Read `conventions.md` from the `aidlc` skill folder first.

## Rules

- Execute only the approved plan. Scope is the whole plan, or the `Pnn` / `Pnn-Tnn` given.
- A task is `[x] Done` only when every test that gates it is `Green` in a recorded verify run.
- Builders MUST NOT edit tests; test authors MUST NOT edit source. If a test seems wrong, that is
  a plan question for the human, not something a builder fixes.
- Max 3 build attempts per task (conventions §9). Then mark `[!] Blocked` and ask the user.
- If a builder reports it needs files outside its list, a new task, or a changed REQ — stop,
  record it under "Deviations from plan" in `04-changes.md`, and ask the user.
- Never commit, push, deploy, or delete data without the user's explicit go-ahead.

## Entry gate

`02-plan.md` has `status: Approved` and `critique` is `Pass` or `Override(D-nn)`, and no open
blocking `Q`. If not, stop and point to `/aidlc-plan <slug>`.

## Procedure

### 1. Prepare

- Read spec, plan, state.json, and existing `03-tests.md` / `04-changes.md` (create from
  templates if missing). Set `phase: implement`.
- **Resume:** skip tasks already `[x]`; continue at the first task that is not.
- Build a schedule: order tasks by `Depends on`; within a ready set, group tasks that are
  `Parallel-safe: yes` AND share no files into one wave.

### 2. Tests first

Invoke the **`aidlc-verify`** skill (Skill tool) in `author` mode for the scope. It dispatches one
`aidlc-test-author` per test ID and then runs them once to confirm they fail for the right reason
(`Red`). Do not start building until Verify reports. A test that already passes before any build
is suspicious — show it to the user; it may mean the REQ is already met or the test is wrong.

### 3. Build waves

For each wave:

1. Dispatch one `aidlc-builder` per task, all in one message so they run in parallel. Each brief
   MUST contain, copied verbatim from the plan: the task block (ID, Goal, Files, Details), the
   REQ/AC text it serves, the test IDs, files and commands that gate it, relevant `EV-nn` /
   `D-nn` lines, and — on retries — the runner's failure evidence from the last attempt.
2. Record each builder's report in `04-changes.md` under its task heading (attempt number, files
   changed, summary). Mark the task `[~] In progress` in the plan. Increment
   `attempts[<task>]` in state.json.
3. Invoke **`aidlc-verify`** in `run` mode with scope = the wave's tasks. Verify runs each gating
   test in its own `aidlc-test-runner` and also re-runs tests of previously completed tasks that
   touch the same files (regression).
4. For each task: all gating tests `Green` → mark `[x] Done` in the plan and changes log.
   Any `Failing` → re-dispatch that task's builder with the evidence (next attempt), or block it
   after attempt 3. `Flaky` → re-run once via Verify; if still flaky, ask the user.
5. Briefly tell the user what finished, what's retrying, what's blocked.

### 4. Finish

1. Invoke **`aidlc-verify`** in `run` mode with scope `full`.
2. Dispatch `aidlc-reviewer` with paths to spec, plan, `03-tests.md`, `04-changes.md`, and the
   list of changed files. It writes `05-verification.md` from the template, with an outcome of
   Accept, Accept with follow-ups, or Reject, and routes each finding.
3. Update state.json (`phase: done` on Accept, else stay in `implement`), and report: tasks done,
   tests green, findings and where each routes. Offer to commit — do not commit unasked.
