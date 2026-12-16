# Writing, Checking and Handing Over the Design Doc

Part of beads-superpowers:brainstorming. Read it before you write the
document, short or full.

## Track the steps (a project)

Add the document stages to the session bead as step children in one
`bd import`: author each step (write the design, builder check, their
review) as JSONL, one issue per line, `"issue_type":"chore"`, an explicit
`"priority"`, `id` omitted, and a `parent-child` dep to the session id, and
pipe it to `bd import -`. Confirm the output shows no `Skipped dependency`.
Close each step as you finish it. If the brainstorm is abandoned, close or
`bd purge` the open steps (import children are permanent, not
self-cleaning) and close the session bead with the reason. A small change
needs no step children.

## What it covers

Write a plain document a talented builder in the domain could plan
from without going back to your human partner. Cover:

- intent and the why
- goals, non-goals, anti-goals
- constraints
- approaches: the two or three you considered, what each trades off,
  which one they picked, and why
- the parts of the how they decided, as they decided them
- what's left to the builder

For a small change, the short design covers the same points in a line
or two each and goes straight to your human partner, without the
builder check.

## Where it goes

In a software repo, `.internal/specs/YYYY-MM-DD-<topic>-design.md`,
committed by path so nothing else already staged goes in with it:
`git add -- "<path>" && git commit -m "<message>" -- "<path>"`. Otherwise,
pick a sensible place and say where. Your human partner's preferences
override both.

## Check it

**Self-check first:** read it once for placeholders ("TBD", "TODO",
empty sections), sections that contradict each other, and requirements
that could be read two ways. Fix those inline.

**Builder check** (for a project): dispatch a fresh subagent with
`../builder-check-prompt.md`. When you tell your human
partner you're writing it up, say a reviewer will read it first and you
may come back once with a few questions. Don't hand over the document
until the check is back. Sort what the builder asks into three piles:

- **Answered already** by the conversation or the project: put the answer
  in the document.
- **Minor:** a sensible builder could settle it without changing what gets
  built. Settle it yourself and mark it in the document as your call.
- **Theirs:** only your human partner can answer it, and the answer changes
  what gets built.

Bring the "theirs" pile in one message, most important first. Update the
document with their answers, then hand it over with a short list of the
calls you made so they can check those while reading. That's the only
round of questions the check produces. Without a subagent tool, read the
document as that builder yourself.

A small change skips the builder check and goes straight to the handover.

## Hand it over

If their yes to your first message already approved this exact design (see
Your First Message), the doc only writes down what they approved: say
where it is and go on to the plan. There is no second gate, but anything in
the doc they have not seen needs one.

Otherwise open the document in their editor, then gate on it.

**⚠️ Run the open command as a standalone Bash call** — never chain it after `bd` commands in the same invocation (e.g., `bd close <id> && open file.md`). The combination hangs.

```bash
# Open in user's preferred editor, with platform fallbacks
if [ -n "$VISUAL" ]; then
  "$VISUAL" "<spec-file-path>"
elif [ -n "$EDITOR" ]; then
  "$EDITOR" "<spec-file-path>"
elif command -v open >/dev/null 2>&1; then
  open "<spec-file-path>"
else
  xdg-open "<spec-file-path>" 2>/dev/null
fi
# If none available: just report the path
```

Then immediately ask via your structured question tool (content below; shape shown in Claude Code schema — adapt to your tool):

<!-- Canonical 3-option stress-test gate — keep identical to writing-plans/SKILL.md -->

```json
{
  "questions": [{
    "question": "Spec opened in your editor at `<path>`. Review it and let me know how to proceed.",
    "header": "Spec review",
    "options": [
      {"label": "Approved + stress-test (Recommended)", "description": "Spec looks good — run an adversarial stress-test before writing the plan"},
      {"label": "Approved", "description": "Spec looks good — skip stress-test and proceed to writing the implementation plan"},
      {"label": "Needs changes", "description": "I want to revise the spec before proceeding"}
    ],
    "multiSelect": false
  }]
}
```

Route on the answer:
- **Approved + stress-test** → invoke `beads-superpowers:stress-test` with the spec path as the Mode-A artifact; when it completes, invoke `beads-superpowers:writing-plans`.
- **Approved** → invoke `beads-superpowers:writing-plans` directly.
- **Needs changes** → revise the document and gate again. Only proceed once approved.

A skipped, dismissed, or auto-resolved answer is not approval.
