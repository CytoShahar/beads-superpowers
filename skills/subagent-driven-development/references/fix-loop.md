# The Fix Loop

Part of beads-superpowers:subagent-driven-development. The task review reported
spec ❌, a Critical or Important finding, or a ⚠️ item you confirmed as a real
gap. Why the rules are shaped this way: `breaker-trip.md`.

Before the loop starts, two routes leave it immediately:

- **Minor findings** never enter the loop. Record each as you go —
  `bd note <epic-id> "Task <N>: minor (deferred): <one-liner>"` — and point
  the final whole-branch review at the list. A roll-up nobody reads is a
  silent discard. A security finding is never Minor.
- **A plan-mandated finding**, or any finding that conflicts with what the
  plan's text requires, is yours to rule on: decide with the spec as the
  binding authority and record the `Ruling:` note before you act. Do not
  dismiss the finding because the plan mandates it, and do not dispatch a fix
  that contradicts the plan without a recorded ruling. A ruling never
  descopes, weakens security, or accepts material risk: those are stop
  classes.

Everything else enters the loop. A fix round is one fix dispatch plus one
scoped re-review. **Five rounds maximum per task.**

**Before round 1, record `ROUND0_HEAD`** — round 0's final commit, not `BASE`
(`bd note <task-id> "ROUND0_HEAD <sha>"`). It is round 1's `<fix-base>` and
the state the breaker can return to.

**Every round:**

1. Dispatch a **fresh implementer** (never resume the last one) with the task
   brief path, the current findings verbatim, and only the **most recent**
   section of the report file. Name the covering test files. It fixes, re-runs
   those tests, and **appends** its fix report to the same report file.
2. If the previous round left findings open, escalate this round's implementer
   to a more capable tier instead of running the same tier again — an extra
   round costs more turns than a tier bump costs tokens. From round 4 on, tell
   it that a prior implementer attempted this task N times and it owns it now.
3. Confirm the fix report contains the covering tests, the command run, and
   the output. Then run `bash scripts/review-package PLAN_FILE <fix-base> HEAD`
   by its absolute path, from the working tree you're executing in, where
   `<fix-base>` is the head the previous review saw.
4. **You (the controller) run the full test suite.** Report the result in
   `[SUITE_STATUS]`.
5. Dispatch a scoped re-review filling `../re-review-prompt.md` with the named
   findings, the brief, the report file, and the printed diff path. New
   Critical/Important breakage in the fix diff joins the open findings.
   Out-of-scope observations are deferred minors or follow-up beads; they
   never extend the loop.
6. Record the round: `bd note <task-id> "fix round <R>/5: <X> addressed, <Y>
   open — <finding one-liners>; commits <a7>..<b7>"`.

**PASS requires the reviewer's verdict AND a green full suite.** On PASS, go
back to `SKILL.md` and close the task. Otherwise the round counter increments;
read this file again before the next round.

Never fix findings yourself in the controller session — your context stays
clean for coordination, and controller fixes skip review.

**The breaker.** If round five closes with findings still open, stop
dispatching and follow `breaker-trip.md`. You adjudicate nothing: every open
finding gets a bead ID with its severity intact, the task bead is `blocked`,
and the round history goes to your human partner, who decides.
