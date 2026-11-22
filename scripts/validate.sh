#!/usr/bin/env bash
# Validate AI-DLC skill and agent definitions: frontmatter present, name matches file/folder,
# description set, agents declare tools, and referenced templates exist.
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
fail=0
err() { echo "FAIL: $*"; fail=1; }

field() {  # field <file> <key> -> value from YAML frontmatter
  awk -v k="$2" 'NR==1 && $0!="---" {exit} NR>1 && $0=="---" {exit}
    NR>1 { if (index($0, k":")==1) { sub("^"k":[ ]*", ""); print; exit } }' "$1"
}

check_common() {  # check_common <file> <expected-name>
  local f="$1" want="$2"
  [[ "$(head -1 "$f")" == "---" ]] || { err "$f: missing frontmatter"; return; }
  local name desc
  name="$(field "$f" name)"; desc="$(field "$f" description)"
  [[ "$name" == "$want" ]] || err "$f: name '$name' should be '$want'"
  [[ ${#desc} -ge 40 ]] || err "$f: description missing or too short"
}

n=0
for f in "$ROOT"/.claude/skills/*/SKILL.md; do
  check_common "$f" "$(basename "$(dirname "$f")")"; n=$((n + 1))
done
for f in "$ROOT"/.claude/agents/*.md; do
  check_common "$f" "$(basename "$f" .md)"
  [[ -n "$(field "$f" tools)" ]] || err "$f: tools not declared"
  [[ -n "$(field "$f" model)" ]] || err "$f: model not declared"
  n=$((n + 1))
done

# Every agent dispatched by a skill must exist, and vice versa.
for a in $(grep -ohE '`aidlc-[a-z-]+`' "$ROOT"/.claude/skills/*/SKILL.md | tr -d '`' | sort -u); do
  [[ -f "$ROOT/.claude/agents/$a.md" || -d "$ROOT/.claude/skills/$a" ]] || err "unknown agent/skill referenced: $a"
done
for f in "$ROOT"/.claude/agents/*.md; do
  a="$(basename "$f" .md)"
  grep -q "\`$a\`" "$ROOT"/.claude/skills/*/SKILL.md || err "agent $a is never dispatched by a skill"
done

# Templates referenced by skills/agents exist.
for t in $(grep -ohE 'templates/[0-9a-z.-]+' "$ROOT"/.claude/skills/*/SKILL.md "$ROOT"/.claude/agents/*.md | sort -u); do
  [[ -f "$ROOT/.claude/skills/aidlc/$t" ]] || err "missing template: $t"
done

# state.json template parses.
python3 -c 'import json,sys; json.load(open(sys.argv[1]))' "$ROOT/.claude/skills/aidlc/templates/state.json" \
  || err "templates/state.json is not valid JSON"

if [[ $fail -eq 0 ]]; then echo "OK: $n definitions valid."; else exit 1; fi
