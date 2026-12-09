---
name: team-dispatch
layer: workflow
purpose: Agent roster, team size, parallel launch, model levels by the common rules, the subagent return block, inbox drain and crash recovery
applies_to:
  task_keywords: ["dispatch", "team", "agents", "parallel", "subagent"]
  loaded_for_modes: ["standard", "full"]
owner: design-lead
---

# Team Dispatch

## Roles

| Agent | When it runs | What it does |
|---|---|---|
| `design-lead` | orchestrator, Standard/Full: the main session with the skill `run-task` | runs the task, critiques, holds the gates; does not draw |
| `figma-analyst` | when an export and breakdown are needed | pulls data through MCP, produces a structured report |
| `handoff-author` | step 8 | writes `handoff.md` |
| `reviewer-designsystem` | review | components, tokens, naming |
| `reviewer-a11y` | review | accessibility |
| `reviewer-ux-copy` | review | copy |

## Team size per mode

| Mode | Roster |
|---|---|
| Quick | one agent, no orchestrator |
| Standard | `design-lead` + `figma-analyst` + 3 reviewers + `handoff-author` |
| Full | the same plus a dedicated DS pass and checkpoints |

More agents is not better. Every extra agent is another context to reconcile.

## Parallelism

Reviewers are **always** launched in one message with several `Agent` calls. They are independent: `reviewer-a11y` must not wait for `reviewer-ux-copy`.

Only genuinely dependent steps run in sequence: `figma-analyst` → reviewers (they need the export), reviewers → `handoff-author` (the spec is written against the final design).

## What an agent receives

```
<spec-bundle>
core: [project, workspace, design-system, naming, ...]
workflows: [task-modes, review-pipeline, ...]
domain: [states, accessibility, ...]
task: <PER_TASK_SPEC_LOCATION>/<task-id>/spec.md
figma: <file-key> · <node-id> · <path to the cached export>
scope: <which frames belong to the task>
</spec-bundle>
```

An agent receives no specs outside the bundle. If it needs another one mid-flight, it returns `SpecsMissing`; the orchestrator decides whether to load it.

## Subagent return

The canon is `LOADER.md` §Subagent return. Each subagent starts its report with this block:

```
Signal: COMPLETE | FAIL | REROUTE
Checkpoint: <path of the checkpoint file>
Blocker: none | <condition>; attempts: <n>; decision needed: <text>
Policy risks: none | <list>
SpecsUsed: [<files that the agent read>]
SpecsMissing: [<files that the agent needed and did not get>]
```

The changed files, the commands and results, the open questions and the findings go to the checkpoint file. If the brief has a `## Report` section, it decides the content after the block; the block stays first.

`SpecsMissing` is feedback for the loader: triggers in `INDEX.md` get corrected from it.

## Model levels

Model levels and escalation are only in the `agent_common_rules` file (`core/workspace.spec.md`), sections 1 and 2. Do not copy the level table here. The default model of an agent is the `model:` field in `.claude/agents/*.md`; the orchestrator passes a higher level with the `model` parameter of the Agent tool.

- Design thinking (pre-spec, DDR, epic charter, a new pattern), the final critique of an epic and the automatic-Full zones of `workflows/task-modes.spec.md` start with a level 4 analysis; level 3 or lower builds the approved design into a handoff.
- A subagent does not change its model. It names the blocker; the orchestrator decides.
- A change of level is recorded with its reason in the task's agent-log (`workflows/agent-log.spec.md`).
- Failed attempts are counted by `workflows/reroute-limits.spec.md`.
- At most 3 subagents run at the same time; one task per run; after delivery the orchestrator stops and reports to the operator (`CLAUDE.md`, Operator-present rule).

## Operational rules

- **Inbox drain before a status report.** The orchestrator reads every incoming message before claiming "reports have not arrived" or "rework 0". The typical failure: reporting "reviewers are silent" while their reports, CRITICALs included, already sit in the inbox.
- **Crash recovery when an agent dies** (API error, session limit). Before re-dispatching, check the working tree and the task folder for the dead agent's results. Verify anything salvaged by re-running the relevant check and commit it separately. If there is nothing to salvage, the re-dispatch brief says so explicitly: "previous run killed, nothing salvaged, start from scratch".

## Constraints

- An agent does not write to Figma (D-02).
- An agent does not edit `core/` specs without an explicit instruction.
- An agent does not close the tracker task — a human or the orchestrator does that at step 9.
- A reviewer does not edit the design: it returns findings.

## Cross-refs

- LOADER.md — how the bundle is assembled
- workflows/review-pipeline.spec.md — review order
- workflows/agent-log.spec.md — the final report
