# Turning a Plan Into Beads

Shared by beads-superpowers:executing-plans and
beads-superpowers:subagent-driven-development. Read it at setup, when no epic
for this plan exists yet. Create the epic, then import the child tasks as
JSONL:

```bash
# 1. Create the epic (→ note its id):
bd create "Epic: <plan-name>" -t epic -p 2 -d "<goal>

## Success Criteria
- <measurable outcome from the plan's Goal>"

# 2. Author the tasks as JSONL — one issue per line, id OMITTED (auto-assigned;
#    a supplied colliding id would overwrite that bead and reset its omitted fields).
#    Parent each to the epic; embed the bd lint-required '## Acceptance Criteria' in
#    'description' (or the 'acceptance_criteria' field). Read `bd import --help` on
#    first use; `bd export <id>` round-trips a real bead as a schema template.
cat <<'EOF' | bd import -
{"title":"Task 1: <title>","issue_type":"task","priority":2,"description":"<summary>\n\n## Acceptance Criteria\n- <outcome>","dependencies":[{"depends_on_id":"<epic-id>","type":"parent-child"}]}
{"title":"Task 2: <title>","issue_type":"task","priority":2,"description":"<summary>\n\n## Acceptance Criteria\n- <outcome>","dependencies":[{"depends_on_id":"<epic-id>","type":"parent-child"}]}
EOF
```

Confirm the import output shows no `Skipped dependency` (a dep to a missing target is skipped, not rolled back). `bd lint` requires `## Success Criteria` in the epic's description and `## Acceptance Criteria` in each task's — embed them as above. Keep the `Task N:` title prefix: it is how a bead maps back to its plan task.

> **Wire task ordering (`blocks`) after the import.** `parent-child` rides the import, but inter-task `blocks` deps do not (children's ids are auto-assigned, so siblings can't reference each other in one file). Capture the ids **scoped to the parent** (a title grep collides with old beads), then wire ordering atomically:
> ```bash
> bd ready --parent <epic-id> --json   # → the child task ids
> printf 'dep add <task-2-id> <task-1-id> blocks\n' | bd batch
> ```
> Note: `bd batch create` does not support `--description`/`--parent`/`--acceptance` — that is why task *creation* uses `bd import`, not `bd batch`.
