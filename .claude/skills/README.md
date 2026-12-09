# `.claude/skills/`

Workspace skills. A skill holds the triggers (`description`) and a short procedure. The rule text stays in `specs/`; the skill names the spec files to read. The commands in `.claude/commands/` (`/design.init`, `/design.audit`, `/design.handoff`, `/design.tokens`, `/design.drift`, `/design.critique`) stay; skills do not duplicate them.

| Skill | Spec that it reads |
|---|---|
| `run-task` | `specs/workflows/task-modes.spec.md` and the files of its step table |
| `brief` | the common rules file (`agent_common_rules`), `brief-template.md`, `bundles.md` |
| `review-pipeline` | `specs/workflows/review-pipeline.spec.md` |
| `research` | `specs/workflows/research.spec.md` |
| `worklog` | `specs/workflows/checkpoint.spec.md`, `specs/workflows/agent-log.spec.md` |
| `template-sync` | `specs/workflows/template-sync.spec.md` |
| `versioning` | `specs/workflows/versioning.spec.md` |
| `anti-slop` | `specs/workflows/critique.spec.md` §6 |
| `domain-figma-structure` | `specs/domain/figma-structure.spec.md` |
| `domain-components` | `specs/domain/components.spec.md` |
| `domain-variables` | `specs/domain/variables.spec.md` |
| `domain-color` | `specs/domain/color.spec.md` |
| `domain-typography` | `specs/domain/typography.spec.md` |
| `domain-layout` | `specs/domain/layout.spec.md` |
| `domain-states` | `specs/domain/states.spec.md` |
| `domain-accessibility` | `specs/domain/accessibility.spec.md` |
| `domain-prototyping` | `specs/domain/prototyping.spec.md` |
| `domain-ux-writing` | `specs/domain/ux-writing.spec.md` |
| `domain-tokens-export` | `specs/domain/tokens-export.spec.md` |
| `domain-handoff` | `specs/domain/handoff.spec.md` |
| `domain-assets` | `specs/domain/assets.spec.md` |

- Each `specs/domain/<n>.spec.md` has one skill `domain-<n>`. The skill body is the same 4 steps for each domain.
- A project adds its own domain spec and its skill as a pair. The description starts with "Project rules for" and names the project triggers.
- The template code skills (`spec-author`, `decomposition`, `tdd-contract`, `codex-review`, `blast-radius`, `drift-check`, the iOS `domain-*` skills) are not here: see `docs/template-sync.md`.
- Budget: one description is 400 bytes or fewer; all descriptions are 9,000 bytes or fewer; `CLAUDE.md` is 12,000 bytes or fewer.
- Check: `scripts/validate-skills.sh`.
