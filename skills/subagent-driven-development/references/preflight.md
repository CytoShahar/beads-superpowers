# The Pre-flight Scan

Part of beads-superpowers:subagent-driven-development. Run it once, before dispatching
Task 1.

Scan the plan for conflicts, writing down what you checked as you check it:

- tasks that contradict each other or the plan's Global Constraints
- anything the plan explicitly mandates that the review rubric treats as a
  defect (a test that asserts nothing, verbatim duplication of a logic block)

The scan's output is a table, not a verdict: one row for every pair of tasks
that share a file or an interface (what one produces against what the other
consumes, and what you found), and one row per task on whether its own text
agrees with itself (its tests against its code, the files it creates against
the files it later touches). "The scan is clean" without those rows is not a
scan you ran.

Record the table on the epic bead (`bd note <epic-id> --file <rows>`). Rule on
each finding before execution begins, with the spec as the binding authority,
and record the ruling beside its row. Findings in a stop class (top of
`SKILL.md`) go to your human partner as **one batched structured question**,
not one interrupt per discovery mid-plan. The review loop remains the net for
conflicts that only emerge from implementation.
