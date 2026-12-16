# Final Review and Finish

Part of beads-superpowers:subagent-driven-development. Every task in the plan is
closed.

**First finish the plan's own closing sections.** The last task's brief ends
at the first plan-level heading after that task (`task-brief` names it on
stderr when it stops), so nothing from that heading to the end of the plan was
in any task brief. Read those sections and run every check they name,
comparing each `Expected:` line (dispatch a fix subagent if one fails). Notes
about writing or handing off the plan (self-review, execution handoff) are not
steps.

**Review the whole branch** — the only place the composite of all fix rounds
is examined. Run `bash scripts/review-package PLAN_FILE MERGE_BASE HEAD` by its
absolute path, from the working tree you're executing in (MERGE_BASE = the
commit the branch started from, e.g. `git merge-base main HEAD`), and dispatch
a most-capable-tier reviewer with the printed path, using
beads-superpowers:requesting-code-review's
[code-reviewer.md](../../requesting-code-review/code-reviewer.md). Give it the
plan's Review Focus section verbatim if it has one, the epic's `Ruling:` notes,
and the `minor (deferred)` notes so it can triage which must be fixed before
merge.

**Findings go to ONE fix subagent** with the complete list — not one fixer per
finding; per-finding fixers each rebuild context and re-run suites. Then
exactly one scoped re-review of the fix wave
(`bash scripts/review-package PLAN_FILE FIX_BASE HEAD`,
[re-review-prompt.md](../re-review-prompt.md)), with the full suite green.
There is no second fix wave: residuals follow the breaker rules
(`breaker-trip.md`) — filed with severity intact and surfaced, never
adjudicated by you.

The reviewer's "Declined to judge" lines are handled per
beads-superpowers:requesting-code-review — filed and surfaced, never silently
decided.

## Finish

Before you delete anything, put these in your final message. Each list is
exhaustive:

- **"Rulings I made":** every `Ruling:` note from the epic and its tasks —
  preflight and mid-plan alike — in the order made, each with what it costs if
  wrong. It is how the decisions you took on your human partner's behalf reach
  them.
- **"Deferred minors":** every `minor (deferred)` note still open. File each
  first, so it outlives the session:
  `bd create "[review] <one-liner>" -t task --parent <epic-id> --notes "Severity: Minor/Confidence:/Evidence:"`.
- Every finding the breaker filed, and the branch name.

**Teardown:** remove this plan's workspace once the final review is clean
**and** each task's outcome and any implementer-raised concerns are recorded in
beads. Reports are the only non-regenerable artifact — delete once the record
is durable. Sibling directories belong to other plans; leave them alone.

Then use beads-superpowers:finishing-a-development-branch.
