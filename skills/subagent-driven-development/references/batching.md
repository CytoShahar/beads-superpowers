# Batching Small Same-Shape Work

Part of beads-superpowers:subagent-driven-development.

When several tasks are each a small, independent edit of the same kind — the
same one-line fix, constant change, or field addition repeated across files —
do not dispatch one subagent per task. Compose ONE brief listing every file
and its change, send it to a single implementer, and review its diff as one
unit; the reviewer checks every listed file has its hunk. Close each task
bead with the batch's commit range.

Reserve one dispatch per task for work that needs its own judgment, tests, or
review surface. (This is distinct from Parallel Batch Mode, `parallel-batch.md`,
which runs *independent* tasks concurrently in separate worktrees.)
