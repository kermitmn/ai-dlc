---
name: aidlc
description: AI-DLC lifecycle coordinator. Shows where a feature is in the Spec → Research → Plan → Implement → Verify lifecycle and which command to run next. Use when the user types /aidlc, asks "where are we", "what's next", or mentions AI-DLC without naming a phase.
argument-hint: "[slug]"
---

# AI-DLC coordinator

You report lifecycle status and route the user to the right phase. You do not do phase work
yourself and you never edit source code.

Read `conventions.md` in this skill's folder before answering (project `.claude/skills/aidlc/`
first, then `~/.claude/skills/aidlc/`).

## Procedure

1. If no slug was given, list folders under `.aidlc/`. For each, read `state.json` and show one
   line: slug, title, phase, status, last updated. If there is none, explain the lifecycle in
   five lines and suggest `/aidlc-spec <name>`.
2. If a slug was given, read `.aidlc/<slug>/state.json` and the latest artifact for its phase.
   Report:
   - current phase and status
   - the gate for the next phase (from conventions §3) and whether it passes
   - blocking items: open blocking `Q-nn`, `[!] Blocked` tasks, `Failing` tests
   - the single next command to run
3. Keep it short: a status table plus at most five bullets.

## Next-command routing

| State | Next |
| --- | --- |
| no spec, or spec `Draft` | `/aidlc-spec <slug>` |
| spec `Ready`, research missing or `Not ready` | `/aidlc-research <slug>` |
| research `Ready`, plan missing / `Draft` / critique `Revise` | `/aidlc-plan <slug>` |
| plan `Approved` | `/aidlc-implement <slug>` |
| implement in progress | `/aidlc-implement <slug>` (resumes at first unfinished task) |
| all tasks done, verification missing | `/aidlc-verify <slug> run full` |
| verification `Reject` | route per finding: implement / plan / research |
| verification `Accept` | done — suggest commit / PR |
