# Customizing

## Models

Each worker agent sets `model:` in its frontmatter (`.claude/agents/*.md`):

| Agent | Default | Reasoning |
| --- | --- | --- |
| aidlc-source-analyst | sonnet | reading + extraction at volume |
| aidlc-plan-critic | opus | judgment-heavy, runs once or twice |
| aidlc-builder | sonnet | code writing; switch to `opus` for hard tasks |
| aidlc-test-author | sonnet | |
| aidlc-test-runner | haiku | runs a command and reports — cheap and many |
| aidlc-reviewer | opus | final judgment |

Use `inherit` to follow your session's model.

## Test stacks

The framework is stack-agnostic; research discovers commands and the plan records one command per
test. Two requirements on your stack:

1. A command must be able to run **a single test by name**, and test names contain the test ID.
   - Jest / Vitest: `npx vitest run -t "TU-003"`
   - pytest: `pytest -k "TU_003"` (use `TU_003` in function names)
   - Go: `go test ./... -run 'TestTU003'`
   - Swift: `xcodebuild test -only-testing:MyAppTests/ExportTests/testTU003`
   - Playwright: `npx playwright test -g "TB-001"`
2. Browser QA tests need a way to start the app (research records it; Verify starts it once per
   run).

If the project has no browser test tooling, research raises it as an option (add Playwright vs.
a manual QA checklist) and you decide.

## Limits you may want to tune

In [conventions.md](../.claude/skills/aidlc/conventions.md):

- build attempts per task (default 3)
- parallel batch size for authors/runners (default 8, in the verify skill)
- critique loops (default 2, in the plan skill)

## Adding an agent

1. Add `.claude/agents/aidlc-<role>.md` with `name`, `description`, `tools`, `model`.
   Give it the fewest tools it needs; read-only roles get no Edit/Write/Bash.
2. Have a phase skill dispatch it, with a self-contained brief (IDs, paths, acceptance condition).
3. Add its role to the boundaries table in conventions §5.
4. Run `scripts/validate.sh`.
