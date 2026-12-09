---
name: template-sync
description: "Compare the workspace harness with the template repository: down, up, migrations. Use when the session hook reports drift, before an epic, and for a PR that changes specs/, .claude/, scripts/ or CLAUDE.md (сверка с шаблоном, upstream, G7)."
argument-hint: "[down|up|all]"
---

# template-sync

Mode: $ARGUMENTS (default `all`). The rule is `specs/workflows/template-sync.spec.md`. Read it first.
The harness is `specs/`, `.claude/`, `drills/`, `scripts/`, `CLAUDE.md`.
The upstream repository and branch are in the table "Who is upstream" of `specs/workflows/template-sync.spec.md`: `tooszovski/ai-workspace` `master` for this template, `tooszovski/design-workspace-template` `main` for a design workspace. Below, `<branch>` is that branch.

## down

1. Make sure that the remote `template` exists (`git remote -v`). If it is absent, add the upstream URL from that table. Run `git fetch template`.
2. Read `.template-sync`. If there is no marker, use the current `template/<branch>` as the base after a manual check of the full tree.
3. Run `git diff --name-status -M <sha>..template/<branch> -- specs .claude drills scripts CLAUDE.md README.md bootstrap`. Then read the diff of each file.
4. Read each file in `.claude/skills/template-sync/migrations/` of `template/<branch>` that has a date after the marker date. Do its steps before you take other files. A migration note also names deleted paths outside this diff, and paths that are absent in the workspace.
5. For each file, decide: take, adapt or reject.
   - Do not break the domain names, the paths and the constitution of the workspace.
   - If a file contradicts `specs/core/project.spec.md` §1, reject it with a reason or write an ADR.
   - A file with status D in the template: delete it in the workspace, unless it holds project content. Move the project content first. Record the decision.
6. Apply the changes.
   1. Run `scripts/validate-specs.sh`.
   2. Run `scripts/validate-skills.sh`.
   3. If `specs/` changed and the vault mirror is in use, run `scripts/vault-mirror.sh`.
   4. Write the rows in the down section of `docs/template-sync.md` (format: `specs/workflows/template-sync.spec.md`). If the journal is absent, create it with that format. On a full re-sync, one row for each directory is permitted when the decision is the same for all of its files.
   5. Set the marker to `template/<branch>` with the date of today. If `.template-sync` is absent, create it.
7. If `specs/core/` or `specs/workflows/` changed, run one task of `drills/typical-tasks.md` by `drills/README.md`. If the drill needs a Figma file that the workspace does not have, skip the drill and record the skip in the journal.
8. Use a separate branch and the PR `docs: sync with template <short sha>`. Do not push protected branches. The owner merges.

## up

1. Read the queue section of `docs/template-sync.md` (format: `specs/workflows/template-sync.spec.md`). If it is empty, read the `git log` of the harness since the last upstream date. Add the missing rows.
2. For each row, remove the domain content. Find the place in a clone of the upstream or in `template/<branch>`. Apply the change. The template also has the validators and `specs/INDEX.md`.
3. In the upstream, use the branch `feat/<workspace>-upstream-<date>` and a PR to `<branch>`.
4. If you have no access to the template, write a patch with `git format-patch` to `docs/template-sync/`. Add the path to the journal.
5. After the merge in the template, move the rows to the done section with the sha.

## Output

Give a short result: the number of files taken, adapted and rejected down, the number of rows given up, the new marker, the PR link.
