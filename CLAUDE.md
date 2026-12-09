# CLAUDE.md

Entry point for Claude Code and each subagent in this design workspace. The rules are in `specs/`. This file is not the source of truth.

## Project

`<PROJECT_NAME>` — product design for `<ORG_NAME>`.

- Primary tool: **Figma** (accessed through Figma MCP)
- Design system: `<DS_LIBRARY_NAME>`, file `<FIGMA_DS_FILE_KEY>`
- Product designs: file `<FIGMA_PRODUCT_FILE_KEY>`
- Platforms: `<PLATFORMS>`
- Spacing scale: base `<SPACING_BASE>` → `<SPACING_SCALE>`
- Accessibility baseline: WCAG `<WCAG_LEVEL>`
- Product interface language: `<DEV_LANGUAGE>`

Constitution D-01..D-14: `specs/core/project.spec.md` §1.

## Layout

- Claude Code starts in the workspace root. Orchestration files (`CLAUDE.md`, `.claude/`, `specs/`) live here.
- Design source lives **in Figma**, not in the repository. Only specs, tokens, and exported assets are stored locally.
- `specs/` is a tracked directory of this repository. Change specs only here, through a PR. The vault has a read-only copy (`scripts/vault-mirror.sh`).
- Per-task artifacts are in the folder `per_task_spec_location` (`specs/core/workspace.spec.md`), `<task-id>/` inside it.
- `./code` is an optional symlink to the implementation repository, only for drift checks and token export. `./exports` holds generated tokens and assets.

Zones in the Obsidian vault. The vault `CLAUDE.md` (onto-vault) has the same table; change both tables together:

| Zone | Who writes | Your role |
|---|---|---|
| `Projects/<P>/Specs/` | the script `vault-mirror.sh` | read only |
| `Projects/<P>/Tasks/` | you | your zone (full path) |
| `Projects/<P>/Requirements/` | human / product team | read only |
| `onto/`, `sources/`, `ontology.yaml`, `.ontovault/` | onto agent | **never touch** |

- A task is complete when its `worklog.md` has the final line `— DONE: <result>`. This line starts the onto agent.
- Link to a vault artifact with the full vault path (`[[Projects/<P>/Tasks/<task-id>/worklog.md]]`), not the base name.

Full contract: `specs/core/vault-contract.spec.md`.

## Precedence

- The file `agent_common_rules` (`specs/core/workspace.spec.md`) wins over this file and over `specs/` when they contradict.
- If a brief lists input files, the brief wins: read only those files and the files that they name as required (common rules, section 3).
- If there is no brief, use the load rules below.

## Load rules

Skills in `.claude/skills/` start by their description. A skill names the spec files to read. Do not read all of `specs/`.

| Before this action | Read this file |
|---|---|
| commit | `specs/core/commits.spec.md`, `specs/workflows/verify.spec.md` |
| branch, push, PR | `specs/core/git-policy.spec.md`, `specs/core/workspace.spec.md` |
| any Figma read | `specs/core/design-system.spec.md`, `specs/core/naming.spec.md` and the matching `domain-*` skill |
| write to the vault | `specs/core/vault-contract.spec.md` |
| a new design task | skill `run-task` |
| a brief | skill `brief` |

Map of all specs: `specs/INDEX.md`. Loader contract: `specs/LOADER.md`. Templates: `specs/per-task/README.md`, epics `specs/per-epic/EPIC-TEMPLATE.md`. Worked example: `bootstrap/examples/`.

Commands:

| Command | What it does |
|---|---|
| `/design.init` | first-run setup: interview and value substitution |
| `/design.audit` | audit a Figma file against DS rules: detached, hardcoded, spacing, states |
| `/design.handoff` | Figma frame → engineering handoff spec |
| `/design.tokens` | Figma variables → tokens JSON, plus platform export |
| `/design.drift` | compare the implementation in `./code` against the design |
| `/design.critique` | design critique: hierarchy, states, accessibility, copy |
| `/template-sync` | skill: reconcile the scaffolding with its template: `down`, `up`, or `all` |

## Hard rules

- **Figma is the only source of truth for visuals.** Local `.md` files describe the design but never replace it: `specs/core/workspace.spec.md`.
- **Never change anything in Figma without explicit human permission.** Claude is read-only in Figma; writes happen only through manual steps in the handoff: `specs/core/design-system.spec.md`.
- **No hardcoded values** where a variable or style exists: `specs/domain/variables.spec.md`.
- **Naming follows the contract**: `specs/core/naming.spec.md`.
- **Every state is mandatory** before handoff: `specs/domain/states.spec.md`.
- **WCAG `<WCAG_LEVEL>` is the floor**, not an aspiration: `specs/domain/accessibility.spec.md`.
- **Conventional Commits (terse, no body), no AI mentions**: `specs/core/commits.spec.md`.
- **Never commit:** `CLAUDE.md`, `*-plan.md`, `.md` instructions, exported PNG mockups, `.figma-cache/`: `specs/core/git-policy.spec.md`.
- **Push only feature branches.** One base for diffs and PRs, `origin/<code_base_branch>`; no local merge; a human merges. The hook `.claude/hooks/git-push-guard.sh` blocks protected refs; server branch protection is the real barrier: `specs/core/git-policy.spec.md`.
- **`[x]` only after the check, with a `✅` link; delivered tasks and accepted DDRs are immutable**: `specs/workflows/artifact-discipline.spec.md`, checks in `specs/workflows/verify.spec.md`.
- **Forbidden vault zones** (`onto/`, `sources/`, `ontology.yaml`): `specs/core/vault-contract.spec.md`.
- **Search first, then an assumption, then a question.** Record each assumption in `assumptions_log` (default `docs/assumptions.md`) and tell the operator: `specs/workflows/clarify.spec.md`, `specs/workflows/decision-gates.spec.md`.
- **The scaffolding syncs with its template both ways.** A change touching `specs/`, `.claude/`, `drills/`, `scripts/`, `CLAUDE.md` carries an `Upstream` section (G7); skill `template-sync`, marker `.template-sync`: `specs/workflows/template-sync.spec.md`.

## Stop conditions

- The Tier 2 list is in `specs/workflows/decision-gates.spec.md` only. In this workspace it includes: a clarify that search and Tier 1 do not close, a design-direction choice, any CRITICAL finding (DS_VIOLATION / A11Y / DESIGN_DRIFT), a change to a public DS component, a scope violation, a reroute limit, a required write to Figma, another team member's zone.
- A brief can mark Tier 2 conditions as not applicable. A condition that the brief does not name stops you; name the condition.
- Do not report `incomplete` without a named blocker.

## Operator-present rule

1. The task pipeline runs only in an interactive session with the operator present.
2. No start from cron, a LaunchAgent, a watcher or a `claude -p` loop on a Pro or Max subscription. An unattended run needs a Console API key.
3. One run does one task. After delivery the agent stops and reports. The next task starts only after an operator message.
4. At most 3 subagents run at the same time.
5. On a usage limit the agent gives the same brief to the other vendor at the same level, or stops. It does not change the Claude account.
6. Project material goes to a second vendor only if `second_vendor_allowed: yes` in `specs/core/workspace.spec.md`.

## Setup

This workspace comes from the `design-workspace-template`; its process rules come from the sibling template `tooszovski/ai-workspace`. If files still contain `<UPPER_CASE>` placeholders, the workspace is not configured:

1. Run `./scripts/setup-tools.sh` (checks Claude Code and node, wires up Figma MCP).
2. Run `/design.init` in Claude Code (or `./scripts/init.sh`). Check with `./scripts/validate-specs.sh` and `./scripts/validate-skills.sh`.
3. Review `specs/core/project.spec.md` (Constitution, DoD, sources of truth), `specs/core/design-system.spec.md` and `specs/domain/*` against the real project.
4. Point the `template` remote at `git@github.com:tooszovski/design-workspace-template.git`, write `.template-sync` (`sha=<template commit> date=<today>`), and start `docs/template-sync.md` per `specs/workflows/template-sync.spec.md`.

Step-by-step guide and the full placeholder table: `README.md`.
