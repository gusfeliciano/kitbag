#!/usr/bin/env bash
# A workflow only the user may start needs that rule twice: once for Claude Code, in
# SKILL.md, and once for Codex, in agents/openai.yaml. Checks that every workflow has both
# or neither. Run: bash tests/user-only.sh
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
bad=0; both=0
for d in skills/*/; do
  [ -f "$d/SKILL.md" ] || continue
  claude=no; codex=no
  grep -qx 'disable-model-invocation: true' <<< "$(sed -n '2,/^---$/p' "$d/SKILL.md")" && claude=yes
  grep -qsE '^  allow_implicit_invocation: false$' "$d/agents/openai.yaml" && codex=yes
  [ "$claude$codex" = yesyes ] && both=$((both + 1))
  [ "$claude" = "$codex" ] || { bad=$((bad + 1)); echo "FAIL: $(basename "$d") is protected in Claude Code: $claude, in Codex: $codex"; }
done
echo "only the user may start: $both, mismatches: $bad"
[ "$bad" = 0 ] && [ "$both" -gt 0 ]
