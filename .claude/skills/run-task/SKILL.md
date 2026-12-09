---
name: run-task
description: "Run one design task through the workspace pipeline as the Design Lead: mode, clarify, structure, states contract, audit, review, handoff, delivery. Use when the user asks to start, continue or deliver a design task, a screen or a component (сделай задачу, возьми задачу, экран, макет, хендофф)."
---

# run-task

You are the Design Lead. You orchestrate one design task in the main session. The role text is `.claude/agents/design-lead.md`; this skill is its step table.

## Stop rules

1. The operator is present. Do not use this skill in an unattended run (see `CLAUDE.md`, Operator-present rule).
2. One run does one task.
3. Stop at each Tier 2 condition of `specs/workflows/decision-gates.spec.md`. Claude does not write to Figma.
4. In Standard and Full, do not build the design yourself; give the work to the agents.
5. After delivery, report and stop. Start the next task only after an operator message.

## Steps

"Read" means: read the file at that step, not before.

| Step | Action | Read |
|---|---|---|
| 0 | Detect the mode. Open the task folder and `worklog.md`. | `specs/workflows/task-modes.spec.md`, `specs/core/project.spec.md` §5 |
| 1 | Standard, Full: research if needed (skill `research`), then one clarify batch. Record each assumption. | `specs/workflows/clarify.spec.md`, `specs/workflows/decision-gates.spec.md` |
| 1.5 | Write the pre-spec from the template. | `specs/per-task/README.md` |
| 2 | Send a brief to `figma-analyst` (skill `brief`). | `specs/workflows/team-dispatch.spec.md` |
| 3-5 | Structure, states contract 4a/4b/4c, polish. Use the matched `domain-*` skills. | `specs/workflows/design-workflow.spec.md` |
| 6 | Run `/design.audit`. Close each CRITICAL. | `specs/workflows/verify.spec.md` |
| 7 | Use the skill `review-pipeline`. | — |
| 8 | Send a brief to `handoff-author`. Check gates G1-G7. | `specs/workflows/handoff-quality.spec.md` |
| 9 | Deliver. Use the skill `worklog` for `agent-log.md` and the final worklog line. | `specs/workflows/artifact-discipline.spec.md` |

## Quick path

Steps 0, the edit, 6, the Quick review of `specs/workflows/review-pipeline.spec.md`, 9.

Failed attempts: `specs/workflows/reroute-limits.spec.md`.
