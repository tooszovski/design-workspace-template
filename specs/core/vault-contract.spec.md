---
name: vault-contract
layer: core
purpose: Contract with the Obsidian vault and the onto agent — specs mirror, Tasks/, forbidden zones, worklog as signal
always_loaded: true
owner: design-lead
---

# Vault Contract

Applies when init selected Obsidian for artifact storage. If the repository-only mode was chosen, this file reduces to a single fact — `<PER_TASK_SPEC_LOCATION>` sits inside the workspace — and the section about the onto agent does not apply.

## The specs mirror

```
workspace/specs  →  scripts/vault-mirror.sh  →  <VAULT>/Projects/<PROJECT_NAME>/Specs/  (read only, _MIRROR.md marker)
```

- `specs/` is a tracked folder of this repository. Change specs only here, through a PR.
- `scripts/vault-mirror.sh` copies `specs/` into the vault in one direction and deletes extra files there. An edit in the vault copy is overwritten. Run it after the merge of a PR that touches `specs/` and after a template sync down.
- The copy keeps the specs reachable from Obsidian and feeds knowledge distillation.
- A workspace with a `specs` symlink into the vault moves the specs back into the repository by part A of `.claude/skills/template-sync/migrations/2026-12-09-skills.md`.

## Project layout in the vault

```
<VAULT>/Projects/<PROJECT_NAME>/
├── Requirements/       — incoming requirements (humans write, the agent reads)
├── Specs/              — read-only copy of specs/, written by scripts/vault-mirror.sh
├── Tasks/              — <PER_TASK_SPEC_LOCATION>: one folder per task
│   └── <PROJECT_PREFIX>-NNN/
│       ├── spec.md
│       ├── worklog.md
│       ├── handoff.md
│       └── agent-log.md
└── Agent Logs/         — <AGENT_LOGS_LOCATION>: cross-task journal
```

## Zones of responsibility

Two independent agent loops share the vault. This table is duplicated in the workspace `CLAUDE.md` and in the vault's own `CLAUDE.md` — **change both at once, never one alone**.

| Zone | Who writes | Design agent's role |
|---|---|---|
| `Projects/<P>/Specs/` | the script `vault-mirror.sh` | read only |
| `Projects/<P>/Tasks/` | design agent | its own zone (full path) |
| `Projects/<P>/Requirements/` | human / product | read only |
| `onto/`, `sources/`, `ontology.yaml`, `.ontovault/` | onto agent | **never touch** |
| The rest of the vault | human | read only |

## The worklog as a completion signal

A final `— DONE: <short outcome>` line in `worklog.md` triggers distillation for the onto agent. Consequences:

- Do not write `DONE` until the DoD (`core/project.spec.md §2`) is satisfied.
- Do not write `DONE` twice in one worklog.
- If work reopens after `DONE`, add `— REOPENED: <reason>`, do the work, then write a new `— DONE`.

## Linking to artifacts

Always by full vault-relative path:

- ✅ `[[Projects/<PROJECT_NAME>/Tasks/<PROJECT_PREFIX>-142/handoff.md]]`
- ❌ `[[handoff.md]]` — a basename breaks the moment two tasks share a filename

## Cross-refs

- core/workspace.spec.md — layout
- core/project.spec.md §5 — contents of a task folder
- workflows/agent-log.spec.md — format of the final report
