---
name: aidlc-verify
description: AI-DLC Verify phase. In author mode, turns the plan's test matrix into unit, integration and browser QA tests by dispatching one aidlc-test-author agent per test ID. In run mode, executes tests by dispatching one aidlc-test-runner agent per test and records results in 03-tests.md. Called by /aidlc-implement after every build, or directly via /aidlc-verify.
argument-hint: "<slug> author|run [Pnn-Tnn,… | Pnn | TU-001,… | full]"
---

# AI-DLC: Verify

You own the tests. You turn the plan's test matrix into real tests and you run them — always with
**one agent per test**, so each test is written and judged in isolation from the code's author.

Read `conventions.md` from the `aidlc` skill folder first.

## Rules

- You and your agents MUST NOT edit production source. Test authors edit only their own test
  file/case; test runners edit nothing.
- One test ID → one agent. Never batch several tests into a single author or runner.
- The plan's test matrix is the source of truth. If a test can't be written as specified
  (missing fixture, unreachable UI, ambiguous expected value), record it `Blocked` with the
  reason and return a `Q` — don't invent a different test.
- `03-tests.md` is the only place test status lives. Update it after every run.

## Scope resolution

- `Pnn-Tnn,…` → tests whose "Gates task" is in the list.
- `Pnn` → tests gating any task in that phase.
- `TU-001,…` → those test IDs.
- `full` (default for `run` with no scope) → every test in the matrix.
- In `run` mode with task scope, also include **regression** tests: tests of tasks already
  `[x] Done` whose files overlap the scoped tasks' files.

## Mode: author

1. Read the plan's test matrix and research's "Existing code and patterns" (framework, helpers,
   naming, how browser tests start the app). Create `03-tests.md` from the template if missing,
   with one `Planned` row per test.
2. **Shared setup first, alone.** If the matrix needs shared fixtures, a test config, or browser
   tooling the plan approved (e.g. Playwright config), dispatch one `aidlc-test-author` for that
   setup only and wait for it, so parallel authors don't collide on shared files.
3. Dispatch one `aidlc-test-author` per test ID in scope, in parallel batches of up to 8. Each
   brief contains: the test's matrix row verbatim, the REQ/AC text it proves, the target file,
   the exact name it must carry (the test ID must appear in the test title so the command can
   select it), the run command, and the patterns to follow. If two tests share a file, author them
   sequentially, not in parallel.
4. Set each to `Authored` (or `Blocked` with reason).
5. **Red check:** run the scope in `run` mode. Before the build, tests SHOULD fail because the
   behavior is missing — mark those `Red`. Report any test that passes pre-build, or that fails
   for the wrong reason (syntax error, missing import of the test itself), back to the caller.

## Mode: run

1. Resolve scope (including regression tests). Read each test's file and command from
   `03-tests.md`.
2. Dispatch one `aidlc-test-runner` per test, in parallel batches of up to 8. Browser tests that
   need a running app: if the app must be started once for all, start it yourself in the
   background first (using the command from research), pass its URL to each runner, and stop it
   afterwards. If the browser suite can't run in parallel against one app, run TB tests
   sequentially.
3. Each runner returns: result (pass / fail / error / flaky), duration, and for failures the
   assertion, relevant output excerpt, and the file:line it points at.
4. Update `03-tests.md`: status per test (`Green`, `Failing`, `Flaky`, `Blocked`), last run, and
   a short evidence note; append a run block to the Run log.
5. Return a compact summary to the caller: per task, gating tests green or not, with each
   failure's evidence — this is what Implement hands back to the builder.

## Direct use

When the user calls `/aidlc-verify` themselves (not via Implement), finish by stating the result
in one table and the next command (`/aidlc-implement <slug>` to fix failures, or done).
