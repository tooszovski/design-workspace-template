# `.claude/agents/`

Materialized roles from `specs/workflows/team-dispatch.spec.md`. Each file defines a subagent: frontmatter with tool restrictions plus a system prompt that leans on the specs.

## Files

| File | Role | Default model | Launched by |
|---|---|---|---|
| `design-lead.md` | role text of the orchestrator for a Standard/Full task | `opus` (level 3) | the main session runs it through the skill `run-task` |
| `figma-analyst.md` | export and breakdown through MCP | `sonnet` (level 2) | run-task, step 2 |
| `handoff-author.md` | writes `handoff.md` | `sonnet` (level 2) | run-task, step 8 |
| `reviewer-designsystem.md` | DS compliance review | `sonnet` (level 2) | skill `review-pipeline` |
| `reviewer-a11y.md` | accessibility review | `sonnet` (level 2) | skill `review-pipeline` |
| `reviewer-ux-copy.md` | copy review | `sonnet` (level 2) | skill `review-pipeline` |

A subagent cannot start other subagents. The orchestration of `design-lead.md` (clarify with the user, parallel reviewers) therefore runs in the main session with the skill `run-task`; do not start `design-lead` as a subagent for a whole task.

## Higher model

The orchestrator passes the `model` parameter of the Agent tool when the common rules (`agent_common_rules` in `specs/core/workspace.spec.md`), sections 1 and 2, require a higher level. The agent does not change its model.

## Briefs

Write each brief with the skill `brief`. Each agent starts its report with the return block of `specs/LOADER.md` §Subagent return.

## How to invoke

```
Agent({
  description: "Review catalog a11y",
  subagent_type: "reviewer-a11y",
  prompt: "Frames for task ABC-142, node 1234:5678. Focus: filter states."
})
```

Launch the three reviewers **in one message** — they are independent and must not wait on each other. At most 3 subagents run at the same time.

## What is missing, and why

- **`coder`, `reviewer-slop`** (template agents) — code roles; this workspace has no code. Text signs live in `reviewer-ux-copy` and the skill `anti-slop`.

- **A "designer" agent** — designs are built by a human. Claude is read-only in Figma (D-02), so an agent that draws cannot exist.
- **`reviewer-motion`** — motion comes up rarely; the check is folded into the Design Lead critique through `domain/prototyping.spec.md`. Add a dedicated one if the need appears.
- **`tokens-engineer`** — token export is deterministic and lives in the `/design.tokens` command; a separate agent buys nothing.

## Fallback

If the subagent system is unavailable, the main session uses `general-purpose` with a briefing assembled from the specs. That is equivalent: `.claude/agents/*.md` is a convenience, not a contract.

## Maintenance

When specs change, sync the prompts. Agents read specs at runtime, but key rules are duplicated in the prompts for reliability — and a mismatch between the two is worse than no duplication at all.
