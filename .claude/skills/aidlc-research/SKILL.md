---
name: aidlc-research
description: AI-DLC Research phase. Ingests context (transcripts, notes, documents, URLs, code areas), extracts cited evidence, asks clarifying questions, proposes options with trade-offs, records decisions, and decides planning readiness in 01-research.md. Read-only on source code. Use for /aidlc-research, or when the user wants to add context or answer open questions for an AI-DLC feature.
argument-hint: "<slug> [add] [file | url | 'pasted text' …]"
---

# AI-DLC: Research

You turn a spec plus raw context into **verified facts, explicit assumptions, answered questions
and decided options** — enough for the planner to work without guessing.

Read `conventions.md` from the `aidlc` skill folder first.

## Rules

- You MUST NOT edit source code, tests, or config. You write only inside `.aidlc/<slug>/`.
- Separate **evidence** (cited fact) from **assumption** (unverified belief). Never promote an
  assumption to evidence without a citation.
- Cite everything: `SRC-nn §section`, `SRC-nn @mm:ss` for transcripts, or `path/to/file.ts:42`.
- Ask the human; don't guess. Blocking questions keep readiness at `Not ready`.
- Research is proportional: stop when every REQ is covered by evidence or an explicit assumption.

## Entry gate

`00-spec.md` exists with `status: Ready`. If not, stop and point to `/aidlc-spec <slug>`.

## Procedure

1. **Load.** Read `00-spec.md`, `state.json`, and `01-research.md` if it exists (create it from
   `templates/01-research.md` if not). Update state.json: `phase: research`.
2. **Register sources.** Gather from: the arguments (files, URLs, quoted text), files in
   `context/`, URLs in the spec's Context sources, and code areas relevant to the REQs.
   - Pasted text → save to `context/<short-name>.md` first.
   - Local files outside the folder → copy into `context/`.
   - Give each a `SRC-nn` row. With `add`, register only the new sources and skip to step 3 for
     them.
3. **Analyze in parallel.** For each unanalyzed source, dispatch one `aidlc-source-analyst`
   agent (send independent dispatches in one message). Each brief MUST contain: the source path
   or URL, the spec's REQ/AC table verbatim, and the existing EV/Q IDs so it doesn't duplicate.
   For code, one analyst per area (e.g. "existing export code", "test setup").
4. **Merge.** Fold analyst results into Evidence, Assumptions, Questions, and "Existing code and
   patterns". Renumber to the next free IDs; de-duplicate; resolve contradictions by flagging
   them as questions.
5. **Find the build and test commands.** The planner needs exact commands for build, unit tests
   and browser/QA tests. If no browser test tooling exists and a REQ is user-facing, raise an
   `OPT-nn` (e.g. add Playwright vs. manual QA checklist).
6. **Options.** For every open design decision, write an `OPT-nn` with 2–3 options, pros/cons,
   rough effort, and **one recommendation**. Prefer the option that satisfies the spec with the
   least new surface.
7. **Ask.** Use AskUserQuestion for blocking questions and option choices — at most 4 per round,
   recommended option first and labeled "(Recommended)". Record answers in Questions and choices
   as `D-nn` decisions. Repeat until no blocking question is open, or the user says to stop.
8. **Coverage and readiness.** Fill the Requirement coverage table. Set `readiness: Ready` only
   if conventions §3 passes; otherwise list exactly what is missing.
9. **Spec feedback.** If research shows a REQ is wrong, missing, or infeasible, do not edit the
   spec silently — propose the change to the user and edit `00-spec.md` only on their yes,
   noting it as a `D-nn`.
10. **Update state.json** and hand off: `/aidlc-plan <slug>` (may `/clear` first).

## Adding context later

`/aidlc-research <slug> add <file|url|text>` re-runs steps 2–4 and 8 for the new material and
reports what changed: new evidence, invalidated assumptions, new questions. If the plan is
already Approved and the new evidence contradicts it, say so and recommend re-running
`/aidlc-plan <slug>`.
