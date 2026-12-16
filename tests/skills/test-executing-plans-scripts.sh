#!/usr/bin/env bash
# tests/skills/test-executing-plans-scripts.sh — run: bash tests/skills/test-executing-plans-scripts.sh
# Behavioral test for executing-plans' task-start / task-done. `bd` is stubbed:
# the assertions are on what the scripts ask beads to do, not on beads itself.
# Scenarios follow upstream superpowers v7.1.0
# tests/claude-code/test-executing-plans-scripts.sh (ledger lines → bd calls).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
S="$ROOT/skills/executing-plans/scripts"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
fail() { echo "FAIL: $1"; exit 1; }

mkdir -p "$TMP/bin" "$TMP/repo" "$TMP/outside"
export BD_LOG="$TMP/bd.log"; : > "$BD_LOG"
cat > "$TMP/bin/bd" <<'STUB'
#!/usr/bin/env bash
printf '%s\n' "$*" >> "$BD_LOG"
exit "${BD_RC:-0}"
STUB
chmod +x "$TMP/bin/bd"; export PATH="$TMP/bin:$PATH"

cd "$TMP/repo"
git init -q .; git config user.email t@t; git config user.name t
printf '# Plan\n\n## Global Constraints\n- keep it small\n\n### Task 1: One\nbody one\n\n### Task 2: Two\nbody two\n' > plan.md
git add plan.md; git commit -qm base
base=$(git rev-parse HEAD)

# 1. task-start prints brief + BASE and notes BASE on the bead
out=$(bash "$S/task-start" plan.md 1 bd-x.1)
brief=$(printf '%s\n' "$out" | sed -n 's/^brief: //p')
[ -f "$brief" ] || fail "task-start brief path is not a file: $out"
grep -q "keep it small" "$brief" || fail "brief lacks the plan's Global Constraints"
grep -q "body one" "$brief" || fail "brief lacks the task body"
grep -q "body two" "$brief" && fail "brief carries another task"
printf '%s\n' "$out" | grep -q "$base" || fail "task-start did not print BASE"
grep -q "bd-x.1.*$base" "$BD_LOG" || fail "BASE not noted on the bead: $(cat "$BD_LOG")"

echo x > f; git add f; git commit -qm work; head=$(git rev-parse --short=7 HEAD)

# 2. a failing test command closes nothing and passes its status through
: > "$BD_LOG"; rc=0
bash "$S/task-done" plan.md 1 bd-x.1 "$base" -- bash -c 'echo broke; exit 7' >/dev/null 2>&1 || rc=$?
[ "$rc" -eq 7 ] || fail "failing command exit was $rc, want 7"
grep -q close "$BD_LOG" && fail "bead closed on a failing command"

# 3. a passing command closes the bead with range, exit status, last line, log name
bash "$S/task-done" plan.md 1 bd-x.1 "$base" -- printf '14/14 pass\r\n' >/dev/null
grep -q "close bd-x.1 --reason" "$BD_LOG" || fail "bead not closed: $(cat "$BD_LOG")"
for want in "${base:0:7}..$head" "exit 0" "14/14 pass" "task-1-tests.log"; do
  grep -qF -- "$want" "$BD_LOG" || fail "close reason lacks '$want': $(cat "$BD_LOG")"
done
grep -q $'\r' "$BD_LOG" && fail "close reason carries a CR"

# 4. silent success still closes
: > "$BD_LOG"; bash "$S/task-done" plan.md 1 bd-x.1 "$base" -- true >/dev/null
grep -qF "exit 0 (no output)" "$BD_LOG" || fail "silent pass not recorded: $(cat "$BD_LOG")"

# 5. a failed bd close is reported, not swallowed
rc=0; BD_RC=1 bash "$S/task-done" plan.md 1 bd-x.1 "$base" -- true >/dev/null 2>&1 || rc=$?
[ "$rc" -ne 0 ] || fail "failed bd close exited 0"

# 6. outside any working tree: refuse, never guess from the plan's path
cd "$TMP/outside"; rc=0
bash "$S/task-start" "$TMP/repo/plan.md" 1 bd-x.1 >/dev/null 2>&1 || rc=$?
[ "$rc" -eq 2 ] || fail "task-start outside a repo exited $rc, want 2"

echo "PASS: executing-plans task-start / task-done"
