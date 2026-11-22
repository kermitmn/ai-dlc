# Relationship to Microsoft HVE Core

AI-DLC is modeled on Microsoft's
[HVE Core](https://microsoft.github.io/hve-core/docs/) and its RPI (Research → Plan → Implement
→ Review) workflow. HVE Core targets GitHub Copilot; AI-DLC is built for Claude Code. No HVE Core
files are copied here — this is an independent implementation of similar ideas.

## Kept from HVE Core

| HVE Core idea | In AI-DLC |
| --- | --- |
| The AI optimizes for verified facts when it knows it can't implement yet | Research and Plan are read-only on source |
| Durable artifacts carry state between phases, not chat history | `.aidlc/<slug>/` files; `/clear` between phases is safe |
| Research separates evidence from assumptions, records readiness | `EV` vs `AS`, `readiness: Ready` gate |
| Plan has stable phase/task IDs (`P01`, `P01-T01`) | Same scheme |
| Independent plan critique: Pass / Revise / Blocked | `aidlc-plan-critic`, same verdicts |
| Checkboxes change only after evidence exists | Task `[x]` only when gating tests are Green |
| Significant deviation → log, update plan, pause | Implement stops, records deviation, asks |
| Review findings with severity and a destination | `VF-nn [sev] … Route: implement/plan/research/follow-up` |
| Use the smallest lifecycle action that fits | Proportionality rules; framework scales down |
| RFC 2119 MUST/SHOULD language in AI artifacts | Used in conventions and skills |

## Changed or added

| Area | HVE Core | AI-DLC | Why |
| --- | --- | --- | --- |
| Starting point | Task context + evidence | Explicit **Spec** phase with REQ/AC IDs | Everything traces to a contract |
| Research input | Workspace + external sources | Also a `context/` drop folder for transcripts, notes, docs; `add` sub-command | You asked to feed in arbitrary context |
| Research output | Evidence + readiness | Plus **Options** with a recommendation and recorded **Decisions** | Research should suggest, not just report |
| Test planning | Validation in the plan | A **test matrix** with one row per test, edge cases mandatory, runnable command per test | Verify needs exact, selectable tests |
| Verification | rpi-review (acceptance) + rpi-refine (subtractive) | Dedicated **Verify** phase: one author agent and one runner agent per test, called after every build; final reviewer | Isolation: a test can't be judged by the agent that wrote the code |
| Orchestration | RPI Agent coordinates; "not an autonomous dispatcher" | Implement skill *is* a dispatcher: parallel builder waves gated by tests | You asked for an orchestrator managing build agents |
| Tooling | Copilot agents (`*.agent.md`), skills, instructions | Claude Code skills (`.claude/skills/*/SKILL.md`) + subagents (`.claude/agents/*.md`) | Claude Code is the target harness |
| Artifact path | `.copilot-tracking/{type}/{date}/{slug}-*.md` | `.aidlc/{slug}/NN-*.md` | One folder per feature is easier to browse and resume |

## Why phase agents are skills, not subagents

In Claude Code, subagents can't spawn other subagents and can't ask the user questions. Research
must ask questions, and Implement/Verify must dispatch workers, so those roles run as **skills in
the main session**. The narrow, single-job roles (analyze one source, write one test, run one
test, build one task, critique, review) are **subagents** with restricted tools. This mirrors HVE
Core's split: agents orchestrate, skills hold procedures — but mapped onto Claude Code's
capabilities.

## Not yet ported

- **rpi-refine** (subtractive "what can we remove" review) — a good candidate for a
  `aidlc-refiner` agent run alongside the reviewer. See [roadmap](roadmap.md).
- **rpi-challenger** (skeptical questioning before acting) — partly covered by the plan critic.
- Artifact linting (`lint:frontmatter`, `lint:md-links`, …) — `scripts/validate.sh` covers the
  basics.
