# AI-DLC — AI Development Lifecycle

A spec-driven, agent-based development lifecycle for [Claude Code](https://claude.com/claude-code).
You write a **Specification**; four lifecycle agents take it from there:

```text
 Spec ──▶ Research ──▶ Plan ──▶ Implement ◀──▶ Verify ──▶ Done
  you      asks,        steps,    orchestrates     one agent
  write    clarifies,   tests,    build agents,    per test:
           options      open Qs   calls Verify     write / run
```

| Phase | Entry point | Writes code? | Main output |
| --- | --- | --- | --- |
| Spec | `/aidlc-spec <name>` | No | `.aidlc/<slug>/00-spec.md` |
| Research | `/aidlc-research <slug> [sources…]` | No | `01-research.md` (evidence, questions, options, decisions) |
| Plan | `/aidlc-plan <slug>` | No | `02-plan.md` (tasks, test matrix, open questions) + `02-plan-critique.md` |
| Implement | `/aidlc-implement <slug>` | Yes (via builder agents) | source changes + `04-changes.md` |
| Verify | `/aidlc-verify <slug> author\|run [scope]` | Tests only | test files + `05-verification.md` |
| Status | `/aidlc [slug]` | No | where you are and what to run next |

The design is adapted from Microsoft's
[HVE Core](https://microsoft.github.io/hve-core/docs/) Research → Plan → Implement → Review (RPI) model,
re-shaped for Claude Code and extended with a dedicated, test-per-agent Verify phase.
See [docs/hve-mapping.md](docs/hve-mapping.md) for what was kept and what changed.

## Core ideas

1. **The spec is the contract.** Every requirement gets an ID (`REQ-01`), every test traces to one.
2. **Phases are separated by durable files, not chat history.** You can `/clear` between phases;
   the next phase reads `.aidlc/<slug>/`.
3. **Read-only until Implement.** Research and Plan never touch source code.
4. **Proportional plans.** The plan is as small as the spec allows — no speculative work —
   and every edge case named in the plan has a test.
5. **One agent, one test.** Verify dispatches a separate, narrowly-scoped agent per test,
   so a test result can't be "talked into" passing by the agent that wrote the code.
6. **Evidence before checkboxes.** A task is done only when its mapped tests pass.

## How orchestration works in Claude Code

Claude Code subagents cannot spawn other subagents, and they cannot ask you questions.
So AI-DLC splits roles into two kinds:

- **Phase skills** (`.claude/skills/aidlc-*`) run in your main session. They are the
  *orchestrators*: they talk to you, read and write the `.aidlc/` artifacts, and dispatch workers.
- **Worker agents** (`.claude/agents/aidlc-*`) do one bounded job each and report back.

```text
main session
├─ /aidlc-research ─┬─ aidlc-source-analyst   (one per source: transcript, doc, URL, repo area)
│                   └─ asks you questions, proposes options
├─ /aidlc-plan ─────── aidlc-plan-critic      (independent critique: Pass / Revise / Blocked)
├─ /aidlc-implement   ← the build orchestrator
│   ├─ /aidlc-verify author ── aidlc-test-author   (one per test ID)
│   ├─ aidlc-builder                               (one per plan task, file-scoped)
│   ├─ /aidlc-verify run ───── aidlc-test-runner   (one per test ID, after every build)
│   └─ aidlc-reviewer                              (final acceptance review)
```

## Quick start

```bash
git clone https://github.com/kermitmn/ai-dlc.git ~/dev/ai-dlc
```

Install into a project (copies skills + agents into its `.claude/`):

```bash
~/dev/ai-dlc/scripts/install.sh /path/to/your/project
```

Or install for every project on this machine (`~/.claude/`):

```bash
~/dev/ai-dlc/scripts/install.sh --global
```

Then, inside the project in Claude Code:

```text
/aidlc-spec customer-export          # interview → 00-spec.md
/aidlc-research customer-export ~/Downloads/kickoff-transcript.txt https://example.com/api-docs
/aidlc-plan customer-export          # plan + test matrix + critique, then you approve
/aidlc-implement customer-export     # tests first, build per task, verify after each build
/aidlc customer-export               # status at any time
```

A worked example lives in [examples/csv-export/](examples/csv-export/).

## Repository layout

```text
.claude/
  skills/
    aidlc/                 status + shared conventions + templates
      SKILL.md
      conventions.md       IDs, statuses, gates, file layout (read by every phase)
      templates/           spec, research, plan, critique, changes, verification, state.json
    aidlc-spec/SKILL.md
    aidlc-research/SKILL.md
    aidlc-plan/SKILL.md
    aidlc-implement/SKILL.md
    aidlc-verify/SKILL.md
  agents/
    aidlc-source-analyst.md
    aidlc-plan-critic.md
    aidlc-builder.md
    aidlc-test-author.md
    aidlc-test-runner.md
    aidlc-reviewer.md
docs/                      lifecycle, artifacts, HVE mapping, customizing
examples/csv-export/       a filled-in .aidlc folder
scripts/                   install.sh, validate.sh
```

## Docs

- [Lifecycle](docs/lifecycle.md) — each phase, its gates, and how they hand off
- [Artifacts](docs/artifacts.md) — the `.aidlc/` folder, IDs, and traceability
- [HVE mapping](docs/hve-mapping.md) — how this relates to Microsoft HVE Core
- [Customizing](docs/customizing.md) — models, test stacks, adding agents
- [Roadmap](docs/roadmap.md) — what to build next

## Status

v0.1 — scaffold. The skills and agents are usable as-is; expect to tune prompts after your first
few real features.
