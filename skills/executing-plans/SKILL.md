---
name: executing-plans
description: Use when executing an implementation plan in the current session as the implementer yourself — your human partner chose Native (inline) execution, or no subagent tool is available
---

# Executing Plans

Execute the plan yourself, task by task, in this session: no implementer
subagent per task, no reviewer per task. One fresh-context review of the
whole branch at the end.

**Announce at start:** "I'm using the executing-plans skill to implement this plan."

**Why inline:** Subagent-driven development pays for a fresh implementer
and a fresh reviewer on every task, each re-reading the codebase from zero.
Native execution pays for one context (yours) plus one reviewer at the end.
What it gives up is a fresh context per task and a second pair of eyes per
task. This skill keeps what those two things bought, by other means: the
brief is the spec, beads is your memory, TDD is the per-task gate, and the
final reviewer is the second pair of eyes.

**Core principle:** The plan already did the thinking. Execute it exactly,
prove each step with a test you watched fail and then pass, and leave a
record in beads that survives your own forgetting.

**Never on main:** if you are on `main` or `master`, your first action is
to create a branch for this plan (see Setup). No commit of this plan lands
on main unless your human partner explicitly asked for main.

**Narration:** between tool calls, narrate at most one short line — the
beads record and the tool results carry the rest.

**Continuous execution:** Do not pause to check in with your human partner
between tasks. They chose Native execution to spend less, not to answer
"should I continue?" after every task. Execute all tasks from the plan
without stopping.

**Rulings, not stalls.** Plan defects and ambiguities the spec settles —
decide them. The spec is the binding authority, the plan is its argument,
and your judgment settles what neither answers. Record every decision on
the epic bead — the same place subagent-driven-development keeps its
rulings, so either executor can pick up the other's — as
`bd note <epic-id> "Task <N>: Ruling: <what you decided> — <why> — cost if wrong: <…>"`,
and keep going. Deviating from the plan without a recorded ruling is a
decision made in secret.

**Production-Grade Doctrine:** a ruling may change *how* a requirement is met, never *whether* — dropping or shrinking a spec requirement is the user's call, not a ruling. Never weaken, bypass, or remove a security control — a security regression is never acceptable.

These stop you, and only these: an irreversible or destructive operation;
a security-sensitive action; a side effect outside this worktree that
norms say you ask about first (a merge, a push to a shared branch, a
publish); a change that would cut or weaken a spec requirement; and a plan
so broken that every path forward is a guess. For those, stop and ask (see
**Blockers** below).

## When to Use

- You have a plan from beads-superpowers:writing-plans and your human
  partner chose Native execution at the handoff.
- Your harness has no subagent tool (see the per-platform references in
  `../using-superpowers/references/`). Never fabricate a dispatch; run the
  plan here.
- Tasks are mostly independent — the same precondition as
  beads-superpowers:subagent-driven-development.

A fully specified plan makes Native execution transcription plus testing:
it runs well on a mid-tier session model, and the one place the most
capable model earns its cost is the final review, which this skill
dispatches separately. Tell your human partner so when they choose Native.

Prefer beads-superpowers:subagent-driven-development when your human
partner wants a review gate on every task, or when the plan is long enough
that its later tasks would run on a compacted context. Native execution
over a long plan still works — beads is what makes it recoverable — but
the last tasks get the least of you.

## The Process

```dot
digraph process {
    rankdir=TB;

    subgraph cluster_per_task {
        label="Per Task";
        "bd ready --claim; task-start: brief + BASE (noted on bead); read the brief" [shape=box];
        "Work the steps in order: TDD, run every verification, read every output" [shape=box];
        "Step output matches plan's Expected?" [shape=diamond];
        "Plan wrong? Rule + bd note. Code wrong? systematic-debugging" [shape=box];
        "Commit as the plan's commit steps say" [shape=box];
        "Completion contract met?" [shape=diamond];
        "task-done: run tests; on pass bd close with evidence" [shape=box];
    }

    "Setup: worktree, epic + task beads, read plan + spec, pre-flight scan" [shape=box];
    "More tasks remain? (bd ready --parent)" [shape=diamond];
    "Final whole-branch review (fresh reviewer, most capable model)" [shape=box];
    "Re-grade, then: Critical/Important → ONE fix pass, each fix RED→GREEN + green suite; Minor → filed bead" [shape=box];
    "Final review clean: delete this plan's workspace" [shape=box];
    "Use beads-superpowers:finishing-a-development-branch" [shape=box style=filled fillcolor=lightgreen];

    "Setup: worktree, epic + task beads, read plan + spec, pre-flight scan" -> "bd ready --claim; task-start: brief + BASE (noted on bead); read the brief";
    "bd ready --claim; task-start: brief + BASE (noted on bead); read the brief" -> "Work the steps in order: TDD, run every verification, read every output";
    "Work the steps in order: TDD, run every verification, read every output" -> "Step output matches plan's Expected?";
    "Step output matches plan's Expected?" -> "Plan wrong? Rule + bd note. Code wrong? systematic-debugging" [label="no"];
    "Plan wrong? Rule + bd note. Code wrong? systematic-debugging" -> "Work the steps in order: TDD, run every verification, read every output";
    "Step output matches plan's Expected?" -> "Commit as the plan's commit steps say" [label="yes, last step"];
    "Commit as the plan's commit steps say" -> "Completion contract met?";
    "Completion contract met?" -> "Work the steps in order: TDD, run every verification, read every output" [label="no - finish the task"];
    "Completion contract met?" -> "task-done: run tests; on pass bd close with evidence" [label="yes"];
    "task-done: run tests; on pass bd close with evidence" -> "More tasks remain? (bd ready --parent)";
    "More tasks remain? (bd ready --parent)" -> "bd ready --claim; task-start: brief + BASE (noted on bead); read the brief" [label="yes"];
    "More tasks remain? (bd ready --parent)" -> "Final whole-branch review (fresh reviewer, most capable model)" [label="no"];
    "Final whole-branch review (fresh reviewer, most capable model)" -> "Re-grade, then: Critical/Important → ONE fix pass, each fix RED→GREEN + green suite; Minor → filed bead";
    "Re-grade, then: Critical/Important → ONE fix pass, each fix RED→GREEN + green suite; Minor → filed bead" -> "Final review clean: delete this plan's workspace";
    "Final review clean: delete this plan's workspace" -> "Use beads-superpowers:finishing-a-development-branch";
}
```

## Setup

Ensure the work happens in an isolated workspace: use
beads-superpowers:using-git-worktrees to create one or verify the existing
one.

**Branch before your first edit.** Run `git branch --show-current`. If it
prints `main` or `master`, create a branch for this plan before touching
any file (a worktree via beads-superpowers:using-git-worktrees, or at least
`git switch -c <plan-file-basename>`), and make every commit there. This
is not a stop: it needs no permission, so do it and keep going. Commit on
main only when your human partner has said in so many words to work on
main. "Execute the plan", "implement it" and "go ahead" are requests to do
the work, not consent to put it on main. Name the branch in your final
message.

Read the plan once and note its context, Global Constraints and Review
Focus. If the plan names a `Spec:`, read that too: the spec is the
authority the plan argues from, and conflicts inside the plan resolve
against it. A plan with no reachable spec gets a note on the epic saying
so — rulings made without one are provisional.

### Beads is the ledger

Conversation memory does not survive compaction. An inline executor that
loses its place re-implements tasks whose commits already exist. **Beads
is your durable ledger** — it survives compaction and is reloaded by the
session hook's composed beads context (or `bd prime`). Do **not** keep a
markdown progress file or harness todos alongside it.

- **Resuming?** If an epic for this plan already exists, run
  `bd ready --parent <epic-id>` and `bd list --parent <epic-id> --status all`:
  closed task beads are DONE — do not redo them; their commits exist in git
  even when your context no longer remembers making them. An
  `in_progress` bead's notes carry its `task-start` BASE. Trust beads and
  `git log` over your own recollection.
- **Fresh start:** create the epic (`bd create "Epic: <plan-name>" -t epic`)
  and import one child task per plan task (`bd import -`), then wire the
  ordering. Follow [plan-beads.md](../subagent-driven-development/references/plan-beads.md)
  exactly: it has the JSONL shape, the sections `bd lint` requires, and how
  to add `blocks` deps.

### Workspace

Briefs, test logs and review packages are scratch, shared with
beads-superpowers:subagent-driven-development so a plan can change
executors mid-flight: `bash ../subagent-driven-development/scripts/sdd-workspace PLAN_FILE`
(by its absolute path, from the working tree you're executing in) prints the plan's self-ignored directory (`.internal/sdd/<plan-basename>/`).
Another plan's directory is never yours to read or write. `git clean -fdx`
destroys it; nothing in it is the record — beads and git are.

**REQUIRED SUB-SKILL:** load beads-superpowers:test-driven-development
now, before Task 1. It governs every step of every task below; a plan
whose steps already say "write the failing test first" does not exempt
you from reading it.

### Pre-flight scan

Before Task 1, scan the plan for conflicts between tasks. The plan's
Interfaces blocks tell you where to look: for every task that consumes
what an earlier task produces, one row — the two tasks, what one produces
against what the other consumes, and what you found. Tasks that share
nothing get no row; a plan whose tasks share nothing gets the single row
`Pre-flight: no shared interfaces`. Record the rows on the epic in one
call (`bd note <epic-id> --file <rows>`). Rule on each conflict with the
spec as the binding authority and record the ruling beside its row.
Conflicts in a stop class above go to your human partner as **one batched
structured question** — each beside the plan text that mandates it —
before Task 1, not one interrupt per discovery mid-plan.

## The Task Loop

Everything you print, and every tool result, stays resident in your
context for the rest of the session. Redirect long test output to a file
in the workspace and read its tail; read a brief, not the whole plan.

### 1. Take the task

1. Get and claim the next task in one call: `bd ready --parent <epic-id> --claim` (use `bd ready --explain` to see dependency reasoning if task ordering is unclear).
2. Run this skill's `bash scripts/task-start PLAN_FILE N <task-id>` by its absolute path, from the working tree you're executing in (N from the bead's `Task N:` title). It prints the brief path and BASE — the commit the task's range is cut from — and notes BASE on the bead. Read the brief for every task, including ones you remember from setup: what you remember is a summary, the brief has the exact values, signatures, and test cases.
3. **Check description quality:** if the claimed bead and its brief are a bare title with no actionable steps, STOP — the task is claimed, so flag it (`bd label add <task-id> human`) so it doesn't dangle in-progress, and surface what is missing.

> **`--claim` consent boundary.** This skill's autonomous take-next / batch-dispatch flow is the one place `bd ready --claim` is legitimate. That autonomous `--claim` is FORBIDDEN wherever the user picks the work (orientation, brainstorming, session close) — the consent gate binds even when this skill is not loaded.

Every tool call is a turn that re-reads your whole context. Bookkeeping
rides along with work — a `bd note` in the same call as the commit, never
in a call of its own.

### 2. Work the steps

The plan's steps are already in RED-GREEN order; follow them in that order
under beads-superpowers:test-driven-development. A test step's code is
written first and run first. Watching it fail is a step, not a formality —
a test that passes before the implementation exists is a finding about the
test.

Every step that runs a command has an `Expected:` line. Run the command,
read its output, and compare. Three outcomes:

- **Matches.** Next step.
- **The code is wrong.** Use beads-superpowers:systematic-debugging. Find
  the cause; never patch the symptom to make the step's output match.
- **The plan is wrong** — a step contradicts the spec, an interface from an
  earlier task doesn't match what this task consumes, a command that
  cannot work. Rule on the smallest change that satisfies the spec, record
  it (`bd note <epic-id> "Task <N>: Ruling: <finding> — <what you decided and why> — cost if wrong: <…>"`),
  and continue. The ruling is carried, not remembered: later tasks that
  touch the same interface read it from the epic.

Commit as the plan's commit steps say. A task that spans several commits
is fine; BASE is what the review range is cut from, never `HEAD~1`.

### 3. The completion contract

Before a task closes, all of the following are true, with evidence in this
session — not inferred from the diff looking right:

- Every test the brief names exists and ran in this task, and you read
  the output.
- The final test run for the task passed — `task-done` is that run, and it
  writes the command, exit status, last output line, and log filename into
  the close reason.
- Every `Expected:` line in the brief was compared against real output.
- Every deviation from the brief has a `Ruling:` note on the epic.

**REQUIRED SUB-SKILL:** beads-superpowers:verification-before-completion
governs the claim. If any item is missing, the task is not complete:
finish it.

### 4. Complete the task

Run this skill's `bash scripts/task-done PLAN_FILE N <task-id> BASE -- <test command>`
by its absolute path, from the working tree you're executing in, with the
project's test command the brief names for the whole task. It
runs the tests, keeps the full output in the workspace, prints the tail,
and — only if they pass — closes the bead with the evidence:

`Completed: commits <base7>..<head7>, tests: <command> → exit 0 — <last output line> (log: task-<N>-tests.log)`

A failing run closes nothing; the task is not complete. A passing command
that prints nothing records `exit 0 (no output)`. Check `bd epic status <epic-id>`
when you want the overall picture, then take the next task.

### Blockers

When one of the stops above hits, classify it:

- **Time-based** (a deploy, an external process): `bd defer <task-id> --until="<date>"`
- **Missing work:** `bd create "Missing: <title>" -t task --parent <epic-id>`, then `bd dep add <blocked-id> <new-id>`
- **Human decision** (cut or weaken a requirement, destructive or security-sensitive step, unguessable plan): `bd label add <task-id> human`, and ask

> **Discovered-work bead stamp:** `bd create "[spec] <title>" -t task --parent <epic-id> --notes "Severity:/Confidence:/Evidence:"` — see `verification-before-completion` → Agent-Filed Bead Discipline.

## Final Review

When every task bead is closed, read
[references/final-review.md](references/final-review.md) and follow it, even
if you read it earlier: it runs the plan's closing sections, the one
fresh-context review of the whole branch (most capable model; do not skip it
or replace it with your own read), the re-grade, the single fix pass with a
RED→GREEN test per fix, and the "Rulings I made" and "Deferred minors" lists
your final message must carry. A security finding is never declined.

Announce: "I'm using the finishing-a-development-branch skill to complete this work."

**REQUIRED SUB-SKILL:** Use beads-superpowers:finishing-a-development-branch
— it includes the **Land the Plane** session close protocol
(`bd close` → `bd dolt push` → `git push` → `git status`).

## Red Flags

| Excuse | Reality |
|--------|---------|
| "They said implement it, and the repo is on main, so main is fine" | The request is to do the work, not where to put it. Branch first; they merge when they're ready. |
| "I remember what Task N says" | You remember a summary. The brief has the exact values. Read it. |
| "The plan's code is right, skip watching the test fail" | A test you never saw fail proves nothing. It is one step. Run it. |
| "I'll run the full suite at the end instead of per step" | Per-step runs are how you learn which step broke it. The end-of-task run is the contract, not a substitute. |
| "The plan is wrong here, I'll just do the right thing" | Do the right thing and note the ruling on the epic. Unrecorded deviation is a decision made in secret. |
| "This requirement is awkward; a ruling can drop it" | A ruling changes how, never whether. Cutting a requirement is your partner's call — stop and ask. |
| "I'll close the beads after a few tasks" | Compaction does not wait for a convenient moment. `task-done` closes each task as it finishes. |
| "Let me check in before the next task" | They chose Native to spend less. Progress prompts spend their time instead. Only the listed stops stop you. |
| "I read my own diff carefully; the final reviewer is redundant" | Same author, same blind spots. The reviewer is the only fresh context this run buys. |
| "Tests should pass, the change was trivial" | "Should" is not evidence. The contract requires the command and its output. |
| "The reviewer said Minor, so it's Minor" | The label graded the spec's silence. Grade what the person gets. Re-grade, then gate. |
| "The fix is obvious, no need for a failing test first" | The failing test is the only proof the finding was real and is now gone. |
| "I'll fix the minors too while I'm in there" | Every minor you fix is work your partner did not ask for. File them; your partner decides. |

**Production-Grade Doctrine:** never skip a verification or drop a task to make progress — `bd defer`/`bd human` are for genuine blockers, never a quiet way to descope required work. Never weaken, bypass, or remove a security control — a security regression is never acceptable.

**Capture what you learned.** At close, record durable, evidence-backed insights (still true next month, tied to a file, test, or command). Never record guesses, one-offs, or secrets (tokens, keys, PII — every memory is injected into all future sessions). Update in place (`bd remember --key <key>`) rather than adding a near-duplicate.

```bash
bd remember "<kind>: <durable, evidence-backed insight>"   # kind: lesson / pattern / design / root-cause / research
```

