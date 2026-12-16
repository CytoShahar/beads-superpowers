# Final Review and Finish (Native Execution)

Part of beads-superpowers:executing-plans. Every task bead in the plan is
closed.

Before the review package, finish the plan's closing sections. The last
task's brief ends at the first plan-level heading after it (`task-brief`
names it), so nothing from there on is in any brief. Read those sections
and run every check they name, comparing each `Expected:` line; fix any
failure like a failing step before building the package. Plan-authoring
notes (self-review, execution handoff) are not steps.

Run `bash ../subagent-driven-development/scripts/review-package PLAN_FILE MERGE_BASE HEAD`
by its absolute path, from the working tree you're executing in (MERGE_BASE = the
commit the branch started from, e.g.
`git merge-base main HEAD`) and review from the file it prints.

**With a subagent tool:** dispatch the reviewer on the most capable
available model — the whole-branch review is a judgment task — using
beads-superpowers:requesting-code-review's
[code-reviewer.md](../../requesting-code-review/code-reviewer.md), with the
package path, the plan and spec paths, the plan's Review Focus section
verbatim if it has one (the input classes and failure modes the plan's
tests do not exercise — the reviewer checks each deliberately), and the
epic's `Ruling:` notes so it can weigh the calls
you made. Specify the model explicitly; an omitted model inherits the
session's, which may not be the most capable. This is the one fresh
context the whole run buys. Do not skip it, and do not replace it with
your own read of the diff.

**Without a subagent tool:** read code-reviewer.md and perform that review
yourself against the package, as a separate pass after the last task
closes. Note `Final review: self-review (no subagent tool)` on the epic,
and say so in your final message: a self-review by the author is weaker
than a fresh reviewer, and your human partner decides whether that is
enough before merge.

Sort the findings before you act on any of them. The reviewer's severity
labels are advice; re-grade first, by effect: the spec is a vision
document, and a finding's grade is what a reasonable person using this
software gets if it ships, not whether the spec names the input that
triggers it. Re-grading may raise a severity, never lower a security
finding. Its "Declined to judge" list is yours too: each line is a ruling
you make and note on the epic, exactly like a plan conflict. Then:

- **Critical and Important** enter the fix pass.
- **Minor** is filed as a bead, never silently dropped:
  `bd create "[review] <one-liner>" -t task --parent <epic-id> --notes "Severity: minor/Confidence:/Evidence:"`,
  and listed in your final message under "Deferred minors". Minors never
  enter the fix pass, and never become rulings.

Fix the Critical and Important findings yourself — you are the
implementer here — in ONE pass. Each fix is verified by TDD, not by a
second reviewer: write the test that reproduces the finding, watch it
fail, make it pass, then run the whole suite. Note each on the epic:
`Final: fixed <finding> — <test name> RED→GREEN, suite <N>/<N>`. A fix
without a test that failed first is not verified; a suite that is not
green after the pass means the pass is not over. Do not dispatch a
re-review: the covering tests answer "addressed" and the green suite
answers "broke nothing".

A Critical or Important finding you believe should not be fixed is not
yours to waive: file it as a bead labelled `human` with your reasoning and
surface it — your human partner decides. A security finding is never
declined. There is no second fix pass.

## Finish

Before you delete anything, collect every `Ruling:` note from the epic
(`bd show <epic-id>` — preflight, mid-plan and final rulings alike) into
your final message under "Rulings I made", in the order you made them, each with what it costs if wrong; every filed minor under "Deferred
minors"; and every `human`-labelled finding. These lists are exhaustive.
Your final message is where the decisions you took on your human
partner's behalf reach them.

When the final review is clean and its fixes are committed, delete this
plan's workspace directory — beads and git history are the record. Sibling
directories belong to other plans; leave them alone.
