# Resuming a Plan

Part of beads-superpowers:subagent-driven-development. An epic for this plan already
exists.

- `bd list --parent <epic-id> --status all`: closed task beads are DONE — do
  not re-dispatch them. Their close reasons carry the commit range, and those
  commits exist in git even when your context no longer remembers them. Trust
  beads and `git log` over your own recollection.
- `bd ready --parent <epic-id>`: the remaining unblocked work.
- An `in_progress` bead was cut off mid-task: `bd show <task-id>` for its BASE
  note. One whose last note is a fix round is mid-loop: resume at the next
  round (`fix-loop.md`), with the counter where the note left it.
- A `blocked` bead tripped the breaker and waits on your human partner.
- `bd show <epic-id>` carries the preflight table, the rulings, and the
  deferred minors. Later tasks that touch a ruled-on interface still follow the
  ruling.

Another plan's epic or workspace directory is never yours to continue. If the
workspace was destroyed (`git clean -fdx`), regenerate briefs and packages with
the scripts; nothing in it is the record.
