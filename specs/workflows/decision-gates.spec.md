---
name: decision-gates
layer: workflow
purpose: Tier 1 auto-proceed and Tier 2 hard stop — when the agent decides, when it asks
applies_to:
  task_keywords: ["decision", "gate", "stop", "ask", "escalation"]
  loaded_for_modes: ["quick", "standard", "full"]
owner: design-lead
---

# Decision Gates

Two tiers. Tier 1: the agent decides and continues, recording the decision. Tier 2: the agent stops and asks a human through `AskUserQuestion`.

## Tier 1 — auto-proceed

The decision is made independently and logged in the worklog as `— AUTO: ...`.

| Situation | Default decision |
|---|---|
| A choice between two equivalent DS components | the one used more often in the product |
| Spacing not specified in the requirements | the nearest scale value under the proximity law |
| Copy wording | per `domain/ux-writing.spec.md` |
| Order of secondary fields | as on existing comparable screens |
| Review returned MINORs only | close them or record them as debt |
| A state is clearly not applicable | mark `n/a` with a reason |

The rule: if the decision is easy to reverse and sets no precedent, it is Tier 1.

**An assumption instead of a question.** When all three hold: (1) a primary source supports it (a spec, the requirements, the DS library, a guideline, a DDR, a thread); (2) it is cheap to reverse (one task, one frame or file; not a public DS component, not user data, not what a regulator sees); (3) it does not change the scope, the dates, or agreements with other people. Record it in the assumptions log and tell the operator in one line:

```
— AUTO: assumption A<N> (<assumptions_log>): <what was assumed>, source: <link>
```

### Assumptions log

The file is `assumptions_log` in `core/workspace.spec.md` (default `docs/assumptions.md`), committed to the workspace. A table row: number, assumption, source, what to redo if it is not confirmed, who confirms, status.

- The number runs through the whole log: `A<N>`, never reused.
- Status: `accepted` → `confirmed` (with a link: who and where) or `cancelled` (what was redone).
- A confirmed assumption moves into a spec or a DDR; the row stays with a link there.
- The task summary for the operator has one line: "accepted A…, depends on …".

## Tier 2 — hard stop

Work halts and the question goes to a human. Continuing "at your own discretion" is forbidden.

| Trigger | Why |
|---|---|
| **Clarify needed** — a product question that a search of the sources does not answer and that does not pass as a Tier 1 assumption | design has no authority to invent a product rule |
| **Another team member's zone** — a change to what other people see or use (engineering, QA, product, analytics, other designers) | not an assumption, even when the three Tier 1 conditions hold |
| **Design direction choice** — several valid options with different consequences | that is a product decision, not an executor's |
| **Any CRITICAL finding** | blocking by definition |
| **Changing a public DS component** | a breaking change for every consumer (D-11) |
| **A write to Figma is required** | Claude is read-only (D-02) |
| **Scope violation** — an edit outside the declared frames | expanding the task without agreement |
| **Reroute limit** — 3 per pair or 5 per task (`workflows/review-pipeline.spec.md`), or no model level left for the next attempt (`workflows/reroute-limits.spec.md`) | an edit loop means the problem is upstream |
| **Conflicting sources of truth** | the §3 table does not resolve the conflict |
| **A clarify answer changes the mode** | the task is no longer the one that was estimated |
| **No Figma MCP access** | continuing would mean guessing |

This is the only place where the Tier 2 list is defined. Other files link to it.

## The brief and Tier 2

A brief can mark Tier 2 conditions as not applicable ("Not applicable here: …"); the subagent does not stop on them. A condition that the brief does not name stops the subagent, and it names the condition. A subagent does not return `incomplete` without a named blocker. Source: the `agent_common_rules` file, section 4.

## Stop format

```markdown
## Tier 2 stop · <PROJECT_PREFIX>-NNN

**Trigger:** <which one from the table>
**Situation:** <2-3 sentences>
**Done so far:** <so the human does not lose context>
**Options:**
- A — <option> → <consequence>
- B — <option> → <consequence>
**Recommendation:** <which one and why>
**Blocked:** <what cannot continue without an answer>
```

The Recommendation line is mandatory: stopping without an opinion hands the whole job back to the human.

## What to do while stopped

Do not idle. Everything that does not depend on the answer gets finished: other states, copy, assets, a draft handoff. Only the dependent branch of work halts.

## Cross-refs

- workflows/clarify.spec.md — question format; search, then assumption, then question
- workflows/reroute-limits.spec.md — failed attempts and model escalation
- core/workspace.spec.md — `assumptions_log`
- workflows/review-pipeline.spec.md — reroute limits
- core/project.spec.md §3 — sources of truth
