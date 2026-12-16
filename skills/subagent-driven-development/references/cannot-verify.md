# "Cannot Verify From Diff" Items

Part of beads-superpowers:subagent-driven-development.

A ⚠️ "cannot verify from diff" item names a requirement that lives in
unchanged code or spans tasks. It does **not** block the rest of the review,
but you (the controller) must resolve each one yourself before closing the
task: you hold the plan and the cross-task context the reviewer lacks. Check
the named requirement against the broader implementation. If it is a real gap,
treat it as a failed spec review — it enters the fix loop with the other
findings. If it is satisfied elsewhere, record where and proceed.
