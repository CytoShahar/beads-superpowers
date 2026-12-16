#!/usr/bin/env bash
# tests/skills/test-skill-size.sh — run: bash tests/skills/test-skill-size.sh
# Ported from upstream superpowers v7.1.0 tests/skill-size/test-skill-size.sh.
#
# After a compaction, Claude Code re-attaches each invoked skill truncated to
# 20,000 characters (upstream #2481). Anything past the cut is gone for the
# rest of the session unless the agent re-reads the file. Content a skill only
# needs sometimes belongs in references/, read fresh at the step that needs it.
#
# Measures bytes, which is stricter than characters for non-ASCII text.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
LIMIT=20000
# Known over the limit; listed so it is visible, not so more can be added.
EXEMPT="write-documentation"

rc=0
for skill in "$ROOT"/skills/*/SKILL.md; do
  name=$(basename "$(dirname "$skill")")
  size=$(wc -c <"$skill" | tr -d ' ')
  [ "$size" -ge "$LIMIT" ] || continue
  case " $EXEMPT " in
    *" $name "*) echo "KNOWN: $name is $size bytes (limit: under $LIMIT)" ;;
    *) echo "FAIL: $name is $size bytes (limit: under $LIMIT) — move material into its references/"; rc=1 ;;
  esac
done
[ "$rc" -eq 0 ] && echo "PASS: every other SKILL.md is under $LIMIT bytes"
exit "$rc"
