#!/usr/bin/env bash
# Install AI-DLC skills and agents into a project's .claude/ or into ~/.claude/ (--global).
set -euo pipefail

usage() {
  echo "usage: $0 <project-dir> | --global   [--force]" >&2
  exit 1
}

[[ $# -ge 1 ]] || usage
SRC="$(cd "$(dirname "$0")/.." && pwd)/.claude"
FORCE=0
TARGET=""
for arg in "$@"; do
  case "$arg" in
    --global) TARGET="$HOME/.claude" ;;
    --force) FORCE=1 ;;
    -h|--help) usage ;;
    *) TARGET="$(cd "$arg" && pwd)/.claude" ;;
  esac
done
[[ -n "$TARGET" ]] || usage

mkdir -p "$TARGET/skills" "$TARGET/agents"

copied=0; skipped=0
copy() {  # copy <src> <dest>
  local src="$1" dest="$2"
  if [[ -e "$dest" && $FORCE -eq 0 ]]; then
    if ! diff -rq "$src" "$dest" >/dev/null 2>&1; then
      echo "skip (exists, differs; use --force): ${dest#$TARGET/}"
      skipped=$((skipped + 1))
      return
    fi
  fi
  rm -rf "$dest"
  cp -R "$src" "$dest"
  copied=$((copied + 1))
}

for d in "$SRC"/skills/aidlc*/; do
  copy "${d%/}" "$TARGET/skills/$(basename "$d")"
done
for f in "$SRC"/agents/aidlc-*.md; do
  copy "$f" "$TARGET/agents/$(basename "$f")"
done

echo "AI-DLC installed to $TARGET ($copied copied, $skipped skipped)."
echo "In Claude Code, run /aidlc to get started."
