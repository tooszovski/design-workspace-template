---
name: reroute-limits
layer: workflow
purpose: "Failed attempts and escalation by the common rules, section 2; the stop format"
applies_to:
  loaded_for_modes: ["quick", "standard", "full"]
owner: design-lead
---

# Reroute Limits

## Source

The source is the file named by `agent_common_rules` in `core/workspace.spec.md`, section 2. This file adds only the project mapping.

## Failed attempt

A failed attempt is one of these:

- a return `Signal: FAIL`;
- a return without a named blocker when the work is not complete;
- a failed check after `Signal: COMPLETE` (`/design.audit`, `scripts/validate-specs.sh`, a gate of `workflows/handoff-quality.spec.md`);
- a review with a new HIGH or CRITICAL finding.

## Escalation

1. Count the failed attempts of one model on one task.
2. After 2 failed attempts of one model, give the next attempt to the next level up.
3. Enter each level one time only.
4. After 2 failures at level 3, level 4 analyses the failures and writes the plan. Then level 3 of the other vendor does the work. Do this only if `second_vendor_allowed: yes` (`core/workspace.spec.md`). If the value of `second_vendor_allowed` is not `yes`, stop after the level 4 plan (Tier 2).
5. Give the findings of the failed attempts to the next model.

## More input files

A `REROUTE` that only asks for more input files (`SpecsMissing`) is not a failed attempt. More than 2 such returns in one task is a Tier 2 stop.

## Stop

When no level is left, stop (Tier 2). Use this format:

```
REROUTE LIMIT — no level left
Attempts: <level: count, ...>
Root cause of the last failure: <text>
Options:
1. Abort — stop and keep the work in progress
2. Return to design — a new level 4 plan
```

## Review rounds

The reroute counters of a review loop (3 per author and reviewer pair, 5 per task) are in `workflows/review-pipeline.spec.md`. This file counts the failed attempts of a model.

## Cross-refs

- workflows/decision-gates.spec.md — Tier 2 stop
- workflows/team-dispatch.spec.md — models and dispatch
- workflows/review-pipeline.spec.md — review rounds
