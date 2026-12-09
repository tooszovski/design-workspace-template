# Input files by role

| Role | Level (common rules, section 1) | Input files |
|---|---|---|
| Level 4 analysis (pre-spec, DDR options, epic charter) | 4 | task spec, `specs/core/project.spec.md`, `specs/core/design-system.spec.md`, `specs/workflows/design-workflow.spec.md`, matched domain specs, `research.md` if it exists |
| `figma-analyst` | 2 | task spec, `specs/domain/figma-structure.spec.md`, `specs/domain/components.spec.md`, `specs/domain/variables.spec.md`, `specs/core/naming.spec.md`, the Figma file key and node ids |
| `reviewer-designsystem`, `reviewer-a11y`, `reviewer-ux-copy` | 2 | task spec, the Figma export of the `figma-analyst`, the reading list of the agent file, `specs/workflows/review-pipeline.spec.md` |
| `handoff-author` | 2 | task spec, the final export, `specs/domain/handoff.spec.md`, `specs/domain/states.spec.md`, `specs/workflows/handoff-quality.spec.md` |

Rule 1 (domain match): run `scripts/validate-specs.sh --keywords <task spec>`. Add each printed domain spec. For a screen task, add `specs/domain/states.spec.md`, `specs/domain/accessibility.spec.md` and `specs/domain/layout.spec.md` (`specs/LOADER.md`, per-task bundle).

Rule 2 (level): the table gives the lowest level. Use level 3 or 4 when the common rules, sections 1 and 2, require it.
