# AI-DLC framework repo

This repo *is* the framework: Claude Code skills (`.claude/skills/aidlc*`) and subagents
(`.claude/agents/aidlc-*`), plus docs and templates. Because they live in `.claude/`, they are
also active when you open Claude Code here — handy for dogfooding.

When editing:

- `conventions.md` is the single source of truth for IDs, gates, statuses and role boundaries.
  Change it first, then update skills/agents/docs that depend on it.
- Keep worker agents single-purpose with the fewest tools they need.
- Phase skills that dispatch workers or ask the user must stay skills (main session), because
  subagents can't spawn subagents or ask questions.
- Run `scripts/validate.sh` before committing.
- Markdown: one H1, no skipped heading levels, language tag on every code fence.
