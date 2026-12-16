# OpenCode Tool Mapping

Skills use Claude Code tool names. When you encounter these in a skill, use your platform equivalent:

| Skill references | OpenCode equivalent |
|-----------------|---------------------|
| `Task` tool (dispatch subagent) | `task` tool + `@mention` syntax |
| Multiple `Task` calls (parallel) | Multiple `@agent` dispatches |
| `Skill` tool (invoke a skill) | Native `skill` tool (compatible) |
| `AskUserQuestion` | Use the built-in `question` tool (default-on in the CLI) |
| `bd` CLI (task tracking via beads) | Use native shell tools with `bd` commands |

**OpenCode V2 (2.0.4+)** renamed tools: `task` → `subagent` (the agent name moves from
`subagent_type` to `agent`; continue a subagent by re-invoking with `sessionID`),
`apply_patch` → `patch` (or `write`/`edit` on models without `patch`), `bash` → `shell`.
Some V2 releases have `todowrite` behind `experimental.todo`; ignore it, since `bd` is the task
ledger on every harness. Skill ids are bare names: drop the `beads-superpowers:` prefix when you
load one (`skill` with `id: "brainstorming"`; V1 calls the field `name`).

## Subagent dispatch

OpenCode supports custom subagents via `.opencode/agents/` (Markdown with YAML frontmatter).
Built-in types: Build (primary), Plan (primary), General (subagent), Explore (subagent, read-only).

When a skill says to dispatch an agent via a prompt template:

1. Find the skill's prompt template file (e.g., `code-reviewer.md`,
   `task-reviewer-prompt.md`)
2. Read the prompt content
3. Fill any template placeholders (`{BASE_SHA}`, `{WHAT_WAS_IMPLEMENTED}`, etc.)
4. Use `@agent` mention or `task` tool to dispatch with the filled content

| Skill instruction | OpenCode equivalent |
|-------------------|---------------------|
| `Subagent (general-purpose):` with template from `code-reviewer.md` | Dispatch via `task` tool with template content |
| `Subagent (general-purpose):` with inline prompt | Dispatch via `task` tool with the same prompt |

## Environment detection

Skills that create worktrees or finish branches should detect their
environment with read-only git commands before proceeding:

```bash
GIT_DIR=$(cd "$(git rev-parse --git-dir)" 2>/dev/null && pwd -P)
GIT_COMMON=$(cd "$(git rev-parse --git-common-dir)" 2>/dev/null && pwd -P)
BRANCH=$(git branch --show-current)
```

- `GIT_DIR != GIT_COMMON` → already in a linked worktree (skip creation)
- `BRANCH` empty → detached HEAD (cannot branch/push/PR)
