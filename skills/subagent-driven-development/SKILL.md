---
name: subagent-driven-development
description: Use when executing implementation plans with independent tasks in the current session
---

# Subagent-Driven Development

Execute plan by dispatching fresh subagent per task, with a single read-only task review after each — one reviewer returns a spec-compliance verdict and a code-quality verdict in one pass.

**Why subagents:** You delegate tasks to specialized agents with isolated context. By precisely crafting their instructions and context, you ensure they stay focused and succeed at their task. They should never inherit your session's context or history — you construct exactly what they need. This also preserves your own context for coordination work.

**Core principle:** Fresh subagent per task + a single read-only task review (spec + quality verdicts in one pass) = high quality, fast iteration

**Continuous execution:** Do not pause to check in with your human partner between tasks. Execute all tasks from the plan without stopping. The only reasons to stop are the stop classes named below, a tripped breaker, or all tasks complete. "Should I continue?" prompts and progress summaries waste their time — they asked you to execute the plan, so execute it.

**Rulings, not stalls.** Conflicts, ambiguities, plan defects — decide them. The spec is the binding authority, the plan is its argument, and your judgment settles what neither answers. Record every decision on the epic bead — `bd note <epic-id> "Ruling: <what you decided> — <why> — <what it costs if wrong>"` — and keep going. A wrong ruling costs rework your human partner can see and undo; a session parked on a question costs their whole day.

**Stop classes — only these stop you; ask them as one batched structured question:** an irreversible or destructive operation; a security-sensitive action; a side effect outside this worktree that norms say you ask about first (a merge, a push to a shared branch, a publish); a plan so broken that every path forward is a guess; and — Production-Grade Doctrine — any call that would drop or defer a required deliverable, weaken correctness or security, or accept material risk. A ruling decides *how* the spec is met, never *whether*: descoping authority is the human's. The breaker is unchanged — at the cap the controller adjudicates nothing.

**Narration:** between tool calls, narrate at most one short line — beads and the tool results carry the record.

## When to Use

```dot
digraph when_to_use {
    "Have implementation plan?" [shape=diamond];
    "Tasks mostly independent?" [shape=diamond];
    "Partner chose inline, or no subagent tool?" [shape=diamond];
    "subagent-driven-development" [shape=box];
    "executing-plans" [shape=box];
    "Manual execution or brainstorm first" [shape=box];

    "Have implementation plan?" -> "Tasks mostly independent?" [label="yes"];
    "Have implementation plan?" -> "Manual execution or brainstorm first" [label="no"];
    "Tasks mostly independent?" -> "Partner chose inline, or no subagent tool?" [label="yes"];
    "Tasks mostly independent?" -> "Manual execution or brainstorm first" [label="no - tightly coupled"];
    "Partner chose inline, or no subagent tool?" -> "executing-plans" [label="yes"];
    "Partner chose inline, or no subagent tool?" -> "subagent-driven-development" [label="no"];
}
```

**vs. Executing Plans (inline):**
- Fresh subagent per task (no context pollution) instead of one context doing every task
- One task review after each task (spec-compliance + code-quality verdicts in one read-only pass) instead of only at the end
- Costs a fresh context per task and per review; inline costs one context plus one final reviewer
- Both run in this session, share the plan workspace and the beads ledger, and never pause between tasks

## The Process

```dot
digraph process {
    rankdir=TB;

    subgraph cluster_per_task {
        label="Per Task";
        "Claim bead, record BASE, dispatch implementer (./implementer-prompt.md)" [shape=box];
        "Implementer asks questions?" [shape=diamond];
        "Answer, provide context" [shape=box];
        "Implementer implements, tests, commits, self-reviews" [shape=box];
        "Review package → task reviewer (./task-reviewer-prompt.md)" [shape=box];
        "Spec ✅ and quality approved?" [shape=diamond];
        "Fix loop (max 5): read references/fix-loop.md before every round" [shape=box];
        "bd close <task-id> with commit range" [shape=box];
        "Breaker: task blocked, findings to the human" [shape=box];
    }

    "Setup: worktree, branch, epic + task beads, plan + spec, pre-flight" [shape=box];
    "More tasks? (bd ready --parent)" [shape=diamond];
    "Final review and finish: references/final-review.md" [shape=box];
    "Use beads-superpowers:finishing-a-development-branch" [shape=box style=filled fillcolor=lightgreen];

    "Setup: worktree, branch, epic + task beads, plan + spec, pre-flight" -> "Claim bead, record BASE, dispatch implementer (./implementer-prompt.md)";
    "Claim bead, record BASE, dispatch implementer (./implementer-prompt.md)" -> "Implementer asks questions?";
    "Implementer asks questions?" -> "Answer, provide context" [label="yes"];
    "Answer, provide context" -> "Implementer implements, tests, commits, self-reviews";
    "Implementer asks questions?" -> "Implementer implements, tests, commits, self-reviews" [label="no"];
    "Implementer implements, tests, commits, self-reviews" -> "Review package → task reviewer (./task-reviewer-prompt.md)";
    "Review package → task reviewer (./task-reviewer-prompt.md)" -> "Spec ✅ and quality approved?";
    "Spec ✅ and quality approved?" -> "bd close <task-id> with commit range" [label="yes"];
    "Spec ✅ and quality approved?" -> "Fix loop (max 5): read references/fix-loop.md before every round" [label="no"];
    "Fix loop (max 5): read references/fix-loop.md before every round" -> "bd close <task-id> with commit range" [label="PASS + suite green"];
    "Fix loop (max 5): read references/fix-loop.md before every round" -> "Breaker: task blocked, findings to the human" [label="round 5 still open"];
    "bd close <task-id> with commit range" -> "More tasks? (bd ready --parent)";
    "More tasks? (bd ready --parent)" -> "Claim bead, record BASE, dispatch implementer (./implementer-prompt.md)" [label="yes"];
    "More tasks? (bd ready --parent)" -> "Final review and finish: references/final-review.md" [label="no"];
    "Final review and finish: references/final-review.md" -> "Use beads-superpowers:finishing-a-development-branch";
}
```

## Setup

Ensure an isolated workspace: use beads-superpowers:using-git-worktrees to
create one or verify the existing one. Before you dispatch Task 1, read
[references/branch-guard.md](references/branch-guard.md) and follow it.

**Beads is your durable ledger.** Conversation memory does not survive
compaction, and controllers that lost their place have re-dispatched entire
completed task sequences — the most expensive failure observed. Beads
survives. Do **not** keep a markdown progress ledger beside it.

- **An epic for this plan already exists?** Read
  [references/resuming.md](references/resuming.md) before anything else.
- **Fresh start:** read the plan once. If it names a `Spec:`, read that too —
  conflicts inside the plan resolve against it. A plan with no reachable spec
  gets an epic note saying so; rulings made without one are provisional. Then
  create the epic and one child bead per task, following
  [references/plan-beads.md](references/plan-beads.md).
- **Workspace:** `bash scripts/sdd-workspace PLAN_FILE` prints the plan's
  git-ignored directory under `.internal/sdd/`, home to its briefs, reports
  and review packages. Use the path it prints, never one you construct: two
  plans sharing a basename get distinct directories, and another plan's is
  never yours to read or write.

Run every helper script through `bash`, **by its absolute path, from the
working tree you're executing in** — the script lives in this skill's
directory, the repository is the one you stand in.

Then read [references/preflight.md](references/preflight.md) and run the
conflict scan it describes. Its table and rulings go on the epic.

## Model Selection

Use the least powerful model that can handle each role to conserve cost and increase speed.

**Always specify the model explicitly when dispatching a subagent.** An omitted model inherits your session's model — often the most expensive — which silently defeats this section.

**Mechanical implementation tasks** (isolated functions, clear specs, 1-2 files): use a fast, cheap model. Most implementation tasks are mechanical when the plan is well-specified.

**Integration and judgment tasks** (multi-file coordination, pattern matching, debugging): use a standard model.

**Architecture and design tasks**: use the most capable available model.

**Review tasks (task review, re-review, final review) default to the most capable tier** — that default is not a cost target to negotiate down. The one narrow exception: reviewing a genuinely small, mechanical diff (1-2 files, low complexity and risk, no design judgment) may use the standard tier — the scaling is by diff size, never by convenience or to cut cost (Production-Grade Doctrine).

**Fix-loop escalation:** when a fix round's re-review still leaves findings open, escalate the next round's implementer to a more capable tier before you simply run another round at the same tier — an extra round costs more turns than a tier bump costs tokens.

**Task complexity signals:**
- Touches 1-2 files with a complete spec → cheap model
- Touches multiple files with integration concerns → standard model
- Requires design judgment or broad codebase understanding → most capable model

## The Task Loop

`bd ready --parent <epic-id>` lists the unblocked tasks. One: run it here.
Several: read [references/parallel-batch.md](references/parallel-batch.md)
(Parallel Batch Mode: one `bd worktree` per task, at most 5 at a time) before
you fan out; never run two implementers in one tree. Several small edits of
the same kind: read [references/batching.md](references/batching.md) first.

> **`--claim` consent boundary.** This skill's autonomous take-next / batch-dispatch flow is the one place `bd ready --claim` is legitimate. That autonomous `--claim` is FORBIDDEN wherever the user picks the work (orientation, brainstorming, session close) — the consent gate binds even when this skill is not loaded.

**Cheaper orchestration (opt-in):** your human partner may ask for the whole loop to run one layer down on a mid-tier model — see [references/nested-controller.md](references/nested-controller.md).

**Waiting on subagents:** never poll with short timeouts, and never sit in one silent, open-ended wait. Keep doing local work; when genuinely idle, wait in bounded stretches (five to ten minutes), and between them post one line of status and chase any child that finished without reporting.

### 1. Dispatch the implementer

Claim the bead and record BASE on it: `bd update <task-id> --claim`,
`bd note <task-id> "BASE $(git rev-parse HEAD)"`.

Everything you paste into a dispatch, and everything a subagent prints back,
stays in your context for the rest of the session. Hand artifacts over as files.

- **Brief:** `bash scripts/task-brief PLAN_FILE N` writes the plan header
  (whose Global Constraints bind every task) and the task's full text to a
  file and prints the path. The dispatch contains: one line on where the task
  fits; the brief path as "read this first — it is your requirements, with the
  exact values to use verbatim"; interfaces, decisions and rulings from
  earlier tasks the brief cannot know; your resolution of any ambiguity; and
  the report path. Never make a subagent read the whole plan file.
- **Report file:** named after the brief (`task-N-report.md`). The full report
  goes there; only status, commits, a one-line test summary and concerns come
  back.
- One task, not the session's history: no pasted summaries of prior tasks.
- **No nested dispatch:** implementers and reviewers never spawn subagents, and
  never touch beads. The templates carry both contracts.

Template: [implementer-prompt.md](implementer-prompt.md). Read it and use its
content as the prompt, with the general-purpose agent type (not a built-in
"implementer" agent, whose own system prompt overrides it).

### 2. Handle the report

**DONE:** go to the review. **Any other status** (DONE_WITH_CONCERNS,
NEEDS_CONTEXT, BLOCKED): read
[references/handling-reports.md](references/handling-reports.md) every time
you get one. Answer an implementer's questions clearly and completely before
it starts.

### 3. Review the task

One read-only reviewer returns both verdicts — spec compliance AND code
quality. Never skip it, never accept a report missing either verdict.

- `bash scripts/review-package PLAN_FILE BASE HEAD` writes the diff and prints
  its path. BASE is the commit you recorded, never `HEAD~1`, which drops all
  but the last commit. Exit 3 means an empty or non-descendant range: the
  implementer committed elsewhere — investigate, never review nothing.
- Give the reviewer the brief, the report file, the package, and the binding
  Global Constraints copied verbatim.
- No open-ended directives ("check all uses") without a task-specific reason,
  and no re-running tests the implementer already ran on the same code.
- **Never pre-judge.** If your prompt contains "do not flag", "don't treat X as
  a defect", "at most Minor", or "the plan chose", stop: let the reviewer raise
  it and handle it in the loop.
- "⚠️ Cannot verify from diff" items: read
  [references/cannot-verify.md](references/cannot-verify.md) before you close
  the task.

Template: [task-reviewer-prompt.md](task-reviewer-prompt.md)

### 4. The fix loop

Triggered by spec ❌, any Critical or Important finding, or a ⚠️ item you
confirmed as a real gap. Read [references/fix-loop.md](references/fix-loop.md)
and follow it. **Read it again before every round**: it holds the five-round
cap, the fresh-implementer rule and the green-suite gate, and your memory of it
does not survive compaction. When round five closes with findings open, the
breaker trips: [references/breaker-trip.md](references/breaker-trip.md).

### 5. Complete the task

`bd close <task-id> --reason "Completed: commits <base7>..<head7>, review clean"`,
in the same message as your other bookkeeping. Never start the next task while
this one has open Critical or Important findings — unless the breaker tripped
and your human partner has decided.

> **Any bead you file along the way** (a blocker, a breaker finding, follow-up work) is stamped Severity / Confidence / Evidence per **Agent-Filed Bead Discipline** (`verification-before-completion`).

## Final Review

When `bd ready --parent <epic-id>` is empty and every task is closed
(`bd epic status <epic-id>`), read
[references/final-review.md](references/final-review.md) and follow it: the
plan's closing sections, the whole-branch review, its single fix wave, the
"Rulings I made" and "Deferred minors" lists, and teardown.

**Capture what you learned.** At close, record durable, evidence-backed insights (still true next month, tied to a file, test, or command). Never record guesses, one-offs, or secrets (tokens, keys, PII — every memory is injected into all future sessions). Update in place (`bd remember --key <key>`) rather than adding a near-duplicate.

```bash
bd remember "<kind>: <durable, evidence-backed insight>"   # kind: lesson / pattern / design / root-cause / research
```

## Red Flags

| Rationalization | Reality |
|---|---|
| "They said implement it, so main is fine" | Branch first (`references/branch-guard.md`) — no exception for size. |
| "Close enough on spec compliance" | Reviewer found spec gaps = not done. Fix it or hit the cap; those are the only exits. |
| "The fix was small, skip the re-review" | Unreviewed fixes are how regressions land. Every round ends with a scoped re-review. |
| "Self-review covers it" | It never replaces the task review. |
| "I'll fix it myself, dispatching is overhead" | Controller fixes pollute your context and skip review. Dispatch a FRESH implementer. |
| "One more round will converge" | Past five rounds the failure is structural. File the findings and surface them. |
| "This finding is obviously wrong, I'll drop it" | Never self-adjudicate. File it with its severity; the user decides. |
| "The implementer spawned its own reviewer — free extra assurance" | A duplicate seat on the same diff. It's a defect to flag, not rigor. |
| "I'll ask which governs and wait" | Rule and record it. Stalling costs the human's day; only the stop classes stop you. |
| "One more task while this review sits open won't hurt" | **Never** move on with a review open. |
| "I'll rule that this requirement can be dropped" | A ruling never descopes, weakens security, or accepts material risk: those are stop classes. |
| "A cheaper review is fine here" | Never trade correctness or security review for cost (Production-Grade Doctrine). |
| "Recording progress in beads is overhead" | It is what survives compaction. |
| "Parallel subagents on different files won't collide" | One `bd worktree` each, **never** the harness's own worktree isolation, max 5. |

## Integration

- **Before:** beads-superpowers:using-git-worktrees, beads-superpowers:writing-plans
- **During:** subagents follow beads-superpowers:test-driven-development; beads-superpowers:receiving-code-review for weighing feedback; beads-superpowers:dispatching-parallel-agents and beads-superpowers:systematic-debugging in parallel batches
- **After:** beads-superpowers:requesting-code-review (final review template), beads-superpowers:finishing-a-development-branch
- **Alternative:** beads-superpowers:executing-plans — inline execution, or no subagent tool
