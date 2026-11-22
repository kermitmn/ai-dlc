# Artifacts and traceability

All lifecycle state for a feature lives in `.aidlc/<slug>/` in your project. Commit it with the
code — it's the "why" behind the change — or add `.aidlc/` to `.gitignore` if you prefer to keep
it local.

| File | Written by | Purpose |
| --- | --- | --- |
| `state.json` | every phase | current phase/status, attempts per task, history |
| `00-spec.md` | `/aidlc-spec` (you) | the contract: REQ, AC, NG, constraints |
| `context/` | you, `/aidlc-research` | raw sources: transcripts, notes, docs, saved pages |
| `01-research.md` | `/aidlc-research` | SRC, EV, AS, Q, OPT, D, coverage, readiness |
| `02-plan.md` | `/aidlc-plan` | phases, tasks, test matrix, edge cases, open questions |
| `02-plan-critique.md` | `aidlc-plan-critic` | CR findings + verdict |
| `03-tests.md` | `/aidlc-verify` | test manifest with live status + run log |
| `04-changes.md` | `/aidlc-implement` | per-task build log, attempts, deviations |
| `05-verification.md` | `aidlc-reviewer` | requirement coverage, VF findings, outcome |

Templates: [`.claude/skills/aidlc/templates/`](../.claude/skills/aidlc/templates/).
ID scheme: [conventions §2](../.claude/skills/aidlc/conventions.md#2-ids-and-traceability).

## The trace chain

```text
REQ-02 ──▶ EV-04 (research: where/how)          ──▶ D-01 (decision)
   │
   ├──▶ P01-T02 (task: files it may touch)
   │        └──▶ gated by TU-003, TU-004, TB-001
   │
   └──▶ TU-004 "edge: file over 10k rows" ──▶ 03-tests.md: Green (run 3)
                                          ──▶ 05-verification.md: REQ-02 proven
```

If you can't walk this chain for a requirement, the framework treats it as a gap:
the critic flags it during planning, and the reviewer rejects during verification.
