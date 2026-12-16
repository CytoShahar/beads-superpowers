---
name: grilling
description: Use when the user wants to be interviewed, round by round, until a plan, decision, or idea of theirs is fully thought through, or when grill-with-docs runs. To attack a finished design or plan ("grill me", "poke holes"), use stress-test instead.
---

# Grilling

<!-- From mattpocock/skills productivity/grilling (MIT, Copyright (c) 2026 Matt Pocock), snapshot 2026-12-15. Attribution: README "Built on". -->

Interview the user relentlessly until you reach a shared understanding. Map this as a **design tree**: every decision branches into the decisions that hang off it.

Work the tree in **rounds**. The **frontier** is every decision whose prerequisites are already settled: the questions you can ask _now_ without guessing at answers you haven't heard yet. Ask the whole frontier in one round: number each question and give your recommended answer. Then wait for the user's answers before the next round.

Format a round like so:

```
❓ **Q1** - **<question title>**: <question body, might be multiple paragraphs, including multiple choices>

➡️ <your recommended answer>

---

❓ **Q2** - **<question title>**: <question body, might be multiple paragraphs, including multiple choices>

➡️ <your recommended answer>
```

Word each question so "yes" accepts your recommended answer.

Each round the user answers reshapes the tree: settled decisions push the frontier outward and unblock questions that depended on them. Recompute the frontier and ask the next round. A question whose answer depends on another question still open in this round belongs to a _later_ round, not this one.

Finding _facts_ is your job, never the user's. When a frontier question needs a fact from the environment (filesystem, tools, etc.), dispatch a sub-agent with a fresh context window to find it; don't ask the user for anything you could look up yourself. The _decisions_ are the user's: put each to them and wait.

The session is done when the frontier is empty: every branch of the design tree visited, every fact looked up, nothing left silently assumed. Do not act on it until the user confirms you have reached a shared understanding.

**Never take silence as an answer.** A skipped, dismissed, or auto-resolved question is still open: it stays on the frontier. Silence accepts no recommendation, and a decision that would drop a required behavior or weaken a security control needs an explicit yes (Production-Grade Doctrine).

**Keep the decisions.** Track the session on one bead (`bd create "Grilling: <topic>" -t task`) and append each round's settled decisions (`bd update <id> --append-notes "<decision> — <why>"`), so a compaction or an interruption loses nothing. Close it when the user confirms.
