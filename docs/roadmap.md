# Roadmap

v0.1 is the scaffold. Suggested next steps, roughly in order:

1. **Dogfood on one real feature** in one of your projects and tune prompts from what goes
   wrong. Capture lessons in `docs/lessons.md`.
2. **Refiner agent** — HVE's subtractive review: after Accept, look for code, deps, or complexity
   to remove. Run in parallel with the reviewer.
3. **Hooks** — a `PreToolUse` hook that blocks Edit/Write to source paths while
   `state.json.phase` is `spec`, `research` or `plan`, enforcing read-only phases mechanically
   rather than by instruction.
4. **Plugin packaging** — ship as a Claude Code plugin so install is one command and updates are
   versioned.
5. **Artifact linter** — extend `scripts/validate.sh` to check a `.aidlc/<slug>/` folder: every
   REQ traced to a task and a test, IDs unique, statuses valid.
6. **Workflow script** — an optional Claude Code Workflow that runs Implement's wave loop
   deterministically for large plans.
7. **Tracker sync** — push plan tasks to Jira/Linear and test results back as comments.
