---
name: brief
description: "Write a brief for a subagent, codex exec or claude -p: template, input files by role, model level, return format. Use before each Agent tool call and each cross-vendor call (бриф, субагент, делегируй)."
---

# brief

1. Read the file named by `agent_common_rules` in `specs/core/workspace.spec.md`, sections 1, 2, 3, 4, 7, 8. If the file is absent, stop and tell the operator.
2. Copy `brief-template.md`. Fill each section.
3. Take the input files from `bundles.md`. Write full paths.
4. In `## Rules`, name each Tier 2 condition of `specs/workflows/decision-gates.spec.md` that is not applicable.
5. Write the brief in ASD-STE100.
6. For a Claude subagent, call the Agent tool. Pass the `model` parameter when the level differs from the agent default.
7. For a cross-vendor call, use `scripts/brief-run.sh`. Before a call that sends client code to a second vendor, read `second_vendor_allowed` in `specs/core/workspace.spec.md`. If the value is not `yes`, do not make the call.
8. Count each failed attempt by `specs/workflows/reroute-limits.spec.md`.
9. Do not run more than 3 subagents at the same time.
