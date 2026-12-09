# Assumptions log

Rule: `specs/workflows/decision-gates.spec.md` §Assumptions log. Key: `assumptions_log` in `specs/core/workspace.spec.md`.

| # | Assumption | Source | What to redo if not confirmed | Who confirms | Status |
|---|---|---|---|---|---|
| A1 | `code_base_branch` and `release_branch` of this template are both `main` | the repository has one branch `main`; `origin/HEAD` points to `main` | change the two lines in `specs/core/workspace.spec.md` | operator | accepted |
| A2 | The main session runs the Design Lead role through the skill `run-task`; `design-lead.md` stays as the role text | a subagent cannot start subagents; template `.claude/agents/README.md` moved the orchestrator to a skill | delete `run-task` or `design-lead.md` | operator | accepted |
