---
name: aidlc-spec
description: AI-DLC Spec phase. Creates .aidlc/<slug>/ and interviews the user to write 00-spec.md — problem, outcome, testable requirements (REQ), acceptance criteria, non-goals, constraints, context sources. Use when starting a new feature, or when the user types /aidlc-spec.
argument-hint: "<feature name or slug>"
---

# AI-DLC: Spec

The spec is the contract every later phase traces to. Your job is to get a **small, testable**
spec written with the user — not to design the solution.

Read `conventions.md` from the `aidlc` skill folder first.

## Rules

- You MUST NOT edit source code or create anything outside `.aidlc/<slug>/`.
- Requirements describe behavior, not implementation. Push back on "use library X" unless it is a
  real constraint — record those under Constraints.
- Every REQ MUST be testable. If you cannot imagine the test, rewrite it with the user.
- Prefer fewer, sharper REQs. Things the user mentions but doesn't need now become `NG-nn`.

## Procedure

1. **Create the folder.** Derive `<slug>` from the argument (kebab-case). If `.aidlc/<slug>/`
   exists, read it and continue from where it stands instead of overwriting. Otherwise copy
   `templates/00-spec.md` and `templates/state.json` into it, create `context/`, and fill
   `slug`, `title`, `created`.
2. **Seed from what you have.** If the user's message, the repo README, or files they point at
   already answer sections, draft those first.
3. **Interview.** Use AskUserQuestion, at most 4 questions per round, offering concrete options
   where possible. Cover in order: problem → outcome → users/scenarios → requirements →
   acceptance criteria → non-goals → constraints → context sources. Stop asking when each section
   has enough to test against; don't interrogate.
4. **Write REQs and ACs.** Number them. Each AC is Given/When/Then and cites a REQ.
5. **Context sources.** Ask what transcripts, notes, docs, or URLs exist. Copy local files into
   `context/` (keep originals untouched) and list URLs in the spec. Research will analyze them.
6. **Readback.** Show the user the REQ and NG tables and ask: "Is this the whole contract?" When
   they confirm, set `status: Ready`.
7. **Update state.json** (`phase: spec`, `status: done` when Ready, history entry).
8. **Hand off:** tell the user the next step is `/aidlc-research <slug>` and that they may
   `/clear` first.
