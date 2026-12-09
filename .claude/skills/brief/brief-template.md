# Brief template

Source: the common rules, section 8 (file `agent_common_rules` in `specs/core/workspace.spec.md`).

```
# Task: <task-id>: <one line>

## Goal
<the result and the acceptance criteria>

## Input files
<full paths from / or ~; the project rules file if needed, for example <workspace>/CLAUDE.md>
Read only these files (common rules, section 3).

## Rules
- Model level <1-4>, reasoning <effort>. Do not change the model. If you cannot finish, report the blocker.
- Stop only for a blocker that needs a human decision (section 4). Not applicable here: <Tier 2 items>.
- No AI attribution in commits, PRs and MRs (section 5).
- Write the report in ASD-STE100 (section 6).
- Work only in <dir>. <Do not commit | Commit on branch <name>; do not push.>
- CAUTION: Do not print secrets. Do not read .env files, tokens or Keychain.
- <If the task builds or runs Claude automation:> Check the work against the Anthropic policies. Report each risk in the final report under `Policy risks`. If a risk is high, stop and report.

## Procedure
1. <step>
2. <step>

## Report
Changed files, commands and results, open questions, the blocker if any, `Policy risks` if applicable.
```

## Return block

Start the report with this block.

```
Signal: COMPLETE | FAIL | REROUTE
Checkpoint: <path of the checkpoint file>
Blocker: none | <condition>; attempts: <n>; decision needed: <text>
Policy risks: none | <list>
SpecsUsed: [<files that the agent read>]
SpecsMissing: [<files that the agent needed and did not get>]
```
