#!/usr/bin/env bash
# Fast consistency checks for vendored NMT skill trees.
#
# Model (see process/next-move-theory/README.md):
#   .agents/skills/  — Codex ($nmt-…) from the official installer
#   .claude/skills/  — Claude Code (/nmt-…) from the same installer (not byte-identical)
#   .cursor/skills/  — copy of .agents/skills (nmt-* + contracts) via sync-cursor-skills.sh
#
# This script FAILS on unintentional drift:
#   - layout mismatch between .agents and .claude
#   - shared files that must match (READABILITY-CONTRACT, references/glossary.md)
#   - .cursor/skills NMT copy out of sync with .agents/skills
#
# SKILL.md and PRODUCER-CONTRACT.md differ by design between Codex and Claude; not compared.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
AGENTS="$ROOT/.agents/skills"
CLAUDE="$ROOT/.claude/skills"
CURSOR="$ROOT/.cursor/skills"

errors=0

fail() {
  echo "ERROR: $*" >&2
  errors=$((errors + 1))
}

require_dir() {
  if [ ! -d "$1" ]; then
    fail "missing directory: $1"
    return 1
  fi
}

require_dir "$AGENTS" || true
require_dir "$CLAUDE" || true
require_dir "$CURSOR" || true
if [ "$errors" -gt 0 ]; then
  exit 1
fi

# --- Same skill folder names (.agents vs .claude) ---
agents_skills="$(find "$AGENTS" -maxdepth 1 -mindepth 1 -type d -name 'nmt-*' -printf '%f\n' | sort)"
claude_skills="$(find "$CLAUDE" -maxdepth 1 -mindepth 1 -type d -name 'nmt-*' -printf '%f\n' | sort)"
if [ "$agents_skills" != "$claude_skills" ]; then
  fail ".agents and .claude nmt-* skill folders differ"
  diff -u <(echo "$agents_skills") <(echo "$claude_skills") >&2 || true
fi

# --- Shared paths must exist on both sides with identical content ---
shared_paths=(
  READABILITY-CONTRACT.md
)
for rel in "${shared_paths[@]}"; do
  a="$AGENTS/$rel"
  c="$CLAUDE/$rel"
  if [ ! -f "$a" ] || [ ! -f "$c" ]; then
    fail "shared file missing on one side: $rel"
    continue
  fi
  if ! cmp -s "$a" "$c"; then
    fail "shared file differs between .agents and .claude: $rel"
  fi
done

while IFS= read -r -d '' glossary; do
  rel="${glossary#"$AGENTS/"}"
  other="$CLAUDE/$rel"
  if [ ! -f "$other" ]; then
    fail "glossary missing in .claude: $rel"
    continue
  fi
  if ! cmp -s "$glossary" "$other"; then
    fail "glossary differs between .agents and .claude: $rel"
  fi
done < <(find "$AGENTS" -path '*/references/glossary.md' -print0)

# --- .cursor must mirror .agents (Codex tree for Cursor) ---
mirror_paths=(
  PRODUCER-CONTRACT.md
  READABILITY-CONTRACT.md
)
for rel in "${mirror_paths[@]}"; do
  if ! cmp -s "$AGENTS/$rel" "$CURSOR/$rel"; then
    fail ".cursor/skills/$rel out of sync with .agents/skills — run: bash process/next-move-theory/sync-cursor-skills.sh"
  fi
done

for d in "$AGENTS"/nmt-*; do
  [ -d "$d" ] || continue
  name="$(basename "$d")"
  dest="$CURSOR/$name"
  if [ ! -d "$dest" ]; then
    fail "missing in .cursor/skills: $name — run sync-cursor-skills.sh"
    continue
  fi
  if ! diff -qr "$d" "$dest" >/dev/null 2>&1; then
    fail ".cursor/skills/$name out of sync with .agents/skills — run: bash process/next-move-theory/sync-cursor-skills.sh"
    diff -rq "$d" "$dest" >&2 || true
  fi
done

# Informational: platform-specific SKILL.md / PRODUCER differ by design
skill_md_diffs="$(diff -qr "$AGENTS" "$CLAUDE" 2>/dev/null | grep 'SKILL\.md\|PRODUCER-CONTRACT' || true)"
if [ -n "$skill_md_diffs" ]; then
  echo "OK: platform-specific differences present in SKILL.md / PRODUCER-CONTRACT (expected)."
fi

if [ "$errors" -gt 0 ]; then
  echo "Skills mirror check failed with $errors error(s)." >&2
  exit 1
fi

echo "Skills mirror check passed (.agents ↔ .claude shared files; .agents ↔ .cursor NMT copy)."