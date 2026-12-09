# Template sync

Upstream for process rules: `tooszovski/ai-workspace` `master`, the sibling iOS workspace template (remote `template`). Marker: `.template-sync`. Rule: `specs/workflows/template-sync.spec.md`.

Design workspaces built from this template use this repository (`tooszovski/design-workspace-template` `main`) as their upstream instead.

## To send

| Date | File / section | Gist | Label |
|---|---|---|---|
| 2026-10-14 | `.claude/hooks/template-sync-check.sh` | Check both `template/master` and `template/main`; read a local clone only from an explicit `TEMPLATE_DIR`, not a hardcoded path | generic |
| 2026-10-14 | `specs/workflows/team-dispatch.spec.md` §Model routing | State that an agent without a `model:` field runs on the session model; the upstream text claims the field is pinned while no agent sets it | generic |
| 2026-12-09 | `.claude/hooks/git-push-guard.sh` | The old design hook denied every `git push --force`, `-f` and `--force-with-lease` on any branch; the template hook decides by ref only. Decide whether the hook also denies a force push of a protected ref written as `+<ref>` or with `--force` to a non-default remote name; `permissions.deny` covers only the `git push --force` and `git push -f` prefixes | generic |
| 2026-12-09 | `scripts/init.sh` | Skip `.claude/skills/template-sync/migrations/` in the placeholder replacement; today init rewrites the `<PROJECT_NAME>` and `<INTEGRATION_BRANCH>` examples in the migration note | generic |
| 2026-12-09 | `scripts/init.sh`, `specs/core/workspace.spec.md` | Init rewrites the `code_base_branch:` and `release_branch:` lines by key, not by token, so a template that holds its own real branch values still initializes | generic |
| 2026-12-09 | `.claude/skills/template-sync/migrations/2026-12-09-skills.md` | Gaps found on the design run: (1) "Absent paths" says take each absent path under `specs/`, but a non-iOS workspace must not take the iOS `specs/domain/*` and code workflows; add "A workspace that is not an iOS workspace takes only the process files that its project rules accept; record each rejected path"; (2) "all 14 process skills" conflicts with the same rule; name the code skills (`spec-author`, `decomposition`, `tdd-contract`, `codex-review`, `blast-radius`) as optional for a non-iOS workspace; (3) `specs/LOADER.md` "take as is" breaks a workspace with its own front matter schema; change to "adapt: take the load model, the return block and the validate-skills section"; (4) acceptance "only optional placeholders" cannot hold for an uninitialized template repository; add "a template repository keeps its init placeholders; list them"; (5) agents of a project need a `model:` line and no `<UPPER_CASE>` placeholders before `validate-skills.sh` passes; add this to Part D | generic |

## Sent upstream

| Date | File / section | Upstream commit |
|---|---|---|
| 2026-10-14 | `workflows/drift-check.spec.md` — comparing the build against the design as its own task after implementation | 834f7f7 |
| 2026-10-14 | `workflows/versioning.spec.md` — versioning public surfaces like an API: change classes, changelog, deprecation, consumer migration | 834f7f7 |
| 2026-10-14 | `scripts/validate-specs.sh` — warn level: unfilled placeholders, spec missing from INDEX, core spec without `always_loaded` | 834f7f7 |
| 2026-10-14 | `domain/states.spec.md` + task template §6a — failure modes inside states: how the user gets out of each state | 834f7f7 |
| 2026-10-14 | `spec:sensitive` marking — sensitive fields named in the spec and masked in previews | 834f7f7 |
| 2026-10-14 | `drills/` — fixed typical tasks plus the scoring rubric for regression runs of the scaffolding | 834f7f7 |

## Down

Range `efc2879..3430c92` (marker `3430c920ed13bb5496fa25267c7fa08a311743cf`). Items marked "morning port" were brought over earlier on 2026-10-14 and verified in this sync.

| Date | Upstream commit | File | Taken / adapted / rejected | Reason |
|---|---|---|---|---|
| 2026-10-14 | 834f7f7 | specs/workflows/template-sync.spec.md | adapted | English; upstream table: this template syncs with the sibling iOS template, design workspaces sync with this template; label `design-only`; G7 also covers direct commits to the template |
| 2026-10-14 | 834f7f7 | .claude/hooks/template-sync-check.sh | adapted | English; checks `template/master` and `template/main`; local clone only via `TEMPLATE_DIR` |
| 2026-10-14 | 834f7f7 | .claude/settings.json | adapted | SessionStart hook added next to the local push guard |
| 2026-10-14 | 834f7f7 | .claude/commands/template-sync.md | adapted | English; design paths; sibling-template guidance; branch and PR rule follows local git-policy |
| 2026-10-14 | 834f7f7 | specs/workflows/handoff-quality.spec.md | adapted | G7 Upstream added as a conditional seventh gate; the `[DEVICE]` line, the PR Privacy section, and the drift-check line rejected: device checks are code-only, privacy is covered by `A11Y-PRIVACY-CHECKLIST.md` in the DoR, drift-check is triggered by the loader |
| 2026-10-14 | 834f7f7 | CLAUDE.md | adapted | template-sync hard rule, `/template-sync` command, provenance step 8, artifact-discipline rule; research line is a morning port; security, device, anti-slop gate, and `code_base_branch` lines rejected as code-only |
| 2026-10-14 | 834f7f7 | README.md | adapted | template-sync paragraph and tree entries |
| 2026-10-14 | 834f7f7 | specs/workflows/verify.spec.md | adapted | design checks: validator, audit, fresh export, gates, node existence, AC to frame links, DDR links; build, test, lint, coverage, and bundle checks rejected as code-only |
| 2026-10-14 | 834f7f7 | specs/workflows/artifact-discipline.spec.md | adapted | checkboxes link to nodes, files, or commits; DDR `accepted`/`superseded` immutable; four checks after splitting a brief; session start and end protocols for Figma work |
| 2026-10-14 | 834f7f7 | specs/workflows/checkpoint.spec.md | adapted | session handover section added with Figma files and `lastModified`; the `estimated_time` yaml field rejected, the local trigger stays "estimate above 2 hours" |
| 2026-10-14 | 834f7f7 | specs/per-task/ADR-TEMPLATE.md | adapted | only the session journal and immutability went into `per-task/DDR-TEMPLATE.md`; plan, final re-check, and code status model rejected |
| 2026-10-14 | 834f7f7 | specs/workflows/anti-slop.spec.md | adapted | only the Text signs S-17..S-20 went into `workflows/critique.spec.md` §6 and `reviewer-ux-copy`; S-01..S-16 rejected as code and test signs |
| 2026-10-14 | 834f7f7 | .claude/agents/reviewer-slop.md | rejected | no separate slop reviewer; text signs live in critique and the copy reviewer |
| 2026-10-14 | 834f7f7 | specs/workflows/team-dispatch.spec.md | adapted | model routing with design roles and signals (automatic-Full zones replace risky domains), inbox drain, crash recovery |
| 2026-10-14 | 834f7f7 | specs/workflows/task-modes.spec.md | adapted | explicit mode is a starting point, only a human downgrades (replaces the local "de-escalation forbidden"), escalation recorded in three places; the `risky_domain` table rejected, the local automatic-Full list covers it |
| 2026-10-14 | 834f7f7 | specs/LOADER.md | adapted | whole-token `task_keywords` matching over title, problem, and scope without the out list; short-keyword error; warn-level list; the `symbols`, `./ios` paths, ADR index, and task-spec yaml rules rejected as code-only |
| 2026-10-14 | 834f7f7 | scripts/validate-specs.sh | adapted | took the short-keyword error and the `--keywords` dry run (`keyword_hits` reads DESIGN-TASK and QUICK sections); "not in INDEX" and "core without always_loaded" were already here, this is where upstream got them; ADR index, `./ios` path, and task-spec yaml checks rejected |
| 2026-10-14 | 834f7f7 | specs/INDEX.md | adapted | template-sync, verify, artifact-discipline added; code rows rejected |
| 2026-10-14 | 834f7f7 | specs/workflows/research.spec.md | adapted | morning port, verified |
| 2026-10-14 | 834f7f7 | specs/per-task/SECURITY-CHECKLIST.md | adapted | morning port as `per-task/A11Y-PRIVACY-CHECKLIST.md`, verified |
| 2026-10-14 | 834f7f7 | specs/per-task/STORY-TEMPLATE.spec.md | adapted | morning port: failure modes as §6a of the design task template, `spec:sensitive`; code yaml fields rejected |
| 2026-10-14 | 834f7f7 | specs/per-task/README.md | adapted | morning port, verified |
| 2026-10-14 | 834f7f7 | specs/workflows/review-pipeline.spec.md | adapted | morning port: four control questions; reviewer-slop ordering rejected |
| 2026-10-14 | 834f7f7 | drills/README.md | adapted | morning port, verified |
| 2026-10-14 | 834f7f7 | drills/typical-tasks.md | adapted | morning port, verified |
| 2026-10-14 | 834f7f7 | specs/workflows/drift-check.spec.md | rejected | originated here; the local design version is more precise for design acceptance |
| 2026-10-14 | 834f7f7 | specs/workflows/versioning.spec.md | rejected | originated here; the upstream version is rewritten for code modules and API contracts |
| 2026-10-14 | 834f7f7 | .claude/commands/drift-check.md | rejected | the local `/design.drift` covers it and is the origin |
| 2026-10-14 | 834f7f7 | specs/workflows/agent-log.spec.md | rejected | Privacy and Drift sections are code-side; sensitive data is covered by `a11y-privacy.md` and `spec:sensitive`, drift-check is a separate later task |
| 2026-10-14 | 834f7f7 | specs/workflows/clarify.spec.md | rejected | the roadmap-decision and SDK-stamp checks lean on code `design.md` and ADRs; reconsider if design epics need a roadmap check |
| 2026-10-14 | 834f7f7 | specs/per-task/QUICK-TEMPLATE.spec.md | rejected | code yaml fields: `estimated_time`, `contract_change`, `risky_domain`, branch, targets |
| 2026-10-14 | 834f7f7 | specs/workflows/spec-authoring.spec.md | rejected | no spec-author role here; the design lead writes the pre-spec |
| 2026-10-14 | 834f7f7 | .claude/agents/spec-author.md | rejected | no spec-author role; its research and checklist hooks went into `design-lead` in the morning port |
| 2026-10-14 | 834f7f7 | specs/workflows/decomposition.spec.md | rejected | `tasks.md` is a code artifact; the four breakdown checks live in `workflows/artifact-discipline.spec.md` §3 |
| 2026-10-14 | 834f7f7 | specs/workflows/task-workflow.spec.md | rejected | code task steps; `workflows/design-workflow.spec.md` is the local equivalent |
| 2026-10-14 | 834f7f7 | specs/workflows/tdd-contract.spec.md | rejected | TDD, code only |
| 2026-10-14 | 834f7f7 | specs/domain/testing.spec.md | rejected | code tests |
| 2026-10-14 | 834f7f7 | specs/domain/device-verification.spec.md | rejected | `[DEVICE]` rows verify built apps on hardware, code only |
| 2026-10-14 | 834f7f7 | specs/domain/di.spec.md | rejected | code only |
| 2026-10-14 | 834f7f7 | specs/domain/swiftui.spec.md | rejected | code only |
| 2026-10-14 | 834f7f7 | specs/core/no-comments.spec.md | rejected | code comments, no design counterpart |
| 2026-10-14 | 834f7f7 | specs/core/project.spec.md | rejected | C-14 and code DoD; the local Constitution D-01..D-14 stands |
| 2026-10-14 | 834f7f7 | specs/core/workspace.spec.md | rejected | `code_base_branch` and `./ios` layout |
| 2026-10-14 | 834f7f7 | specs/core/git-policy.spec.md | rejected | code base-branch rules |
| 2026-10-14 | 834f7f7 | specs/workflows/gitflow.spec.md | rejected | code gitflow |
| 2026-10-14 | 834f7f7 | specs/workflows/codex-review.spec.md | rejected | Codex code review |
| 2026-10-14 | 834f7f7 | scripts/codex-review.sh | rejected | Codex code review |
| 2026-10-14 | 834f7f7 | scripts/codex-adversarial.prompt | rejected | Codex code review |
| 2026-10-14 | 834f7f7 | .claude/hooks/git-push-guard.sh | rejected | code branch model; the local guard for integration and release branches stays |
| 2026-10-14 | 834f7f7 | scripts/test-push-guard.sh | rejected | tests for the code push guard |
| 2026-10-14 | 834f7f7 | scripts/init.sh | rejected | the Nextcloud vault path fix is already here (18275b3) |
| 2026-10-14 | 834f7f7 | docs/adr/README.md | rejected | code ADR index; DDRs live in task folders |
| 2026-10-14 | 834f7f7 | .claude/agents/coder.md | rejected | code role |
| 2026-10-14 | 834f7f7 | .claude/agents/reviewer-concurrency.md | rejected | code role |
| 2026-10-14 | 834f7f7 | .claude/agents/reviewer-networking.md | rejected | code role |
| 2026-10-14 | 834f7f7 | .claude/agents/reviewer-swiftui.md | rejected | code role |
| 2026-10-14 | 1c0b6d5 | .claude/agents/tech-lead.md | rejected | code role; ending with a PR instead of a local merge is already covered by the local git-policy |
| 2026-10-14 | 1c0b6d5 | .claude/commands/speckit.implement.md | rejected | Spec Kit implement command, code only |
| 2026-10-14 | b788dd5 | specs/core/workspace.spec.md | rejected | code workspace spec with `code_base_branch` and Codex review; no counterpart here |
| 2026-10-14 | b788dd5 | specs/workflows/task-modes.spec.md | rejected | Codex review was rejected in 834f7f7; no `/codex:` mentions in this workspace |
| 2026-10-14 | b788dd5 | specs/workflows/blast-radius.spec.md | rejected | code contract checks; not part of this workspace |
| 2026-10-14 | b788dd5 | .claude/agents/tech-lead.md | rejected | code role; the design lead has no Codex step |
| 2026-10-14 | b788dd5 | .claude/commands/speckit.implement.md | rejected | Spec Kit implement command, code only |
| 2026-10-14 | b788dd5 | README.md | rejected | README has no Codex entries to replace |
| 2026-10-14 | b788dd5 | bootstrap/REQUIREMENTS.md | rejected | no Codex plugin or CLI among design requirements |
| 2026-10-14 | b788dd5 | bootstrap/examples/worklog-example.md | rejected | code worklog example; no Codex line here |
| 2026-10-14 | 3430c92 | scripts/validate-specs.sh (Cross-refs) | adapted | local validator walks files with `find`; switched to `find -L` so a symlinked `specs/` is not skipped |
| 2026-10-14 | 8cdc0c9 | .claude/settings.json, core/commits.spec.md | take | attribution and Co-Authored-By switched off in settings; owner's call: no trailer anywhere |

Range `8cdc0c9..6bf25ea` (marker `6bf25ea`), full re-sync by `.claude/skills/template-sync/migrations/2026-12-09-skills.md`. Part A skipped: `specs` is a directory. Project rule in force: `specs/workflows/template-sync.spec.md` §Who is upstream, "code-only mechanics are rejected by default"; where the operator brief of 2026-12-09 asked for a template file as is (push guard, validators, workspace keys), the brief wins.

| Date | Upstream commit | File | Taken / adapted / rejected | Reason |
|---|---|---|---|---|
| 2026-12-09 | 6bf25ea | .gitignore | adapted | `/ios`, `certificates/`, `__pycache__/` added; exceptions for hooks, settings.json, commands were present; project lines kept; `git ls-files -ci` prints only `CLAUDE.md`, a project line from before the sync (the template force-adds it) |
| 2026-12-09 | 6bf25ea | .claude/hooks/git-push-guard.sh | taken | byte-identical; the old project check "deny every force push" is a queue row above |
| 2026-12-09 | 6bf25ea | .claude/settings.json | adapted | template `permissions.deny` merged in (the project had no deny list); hooks and attribution kept |
| 2026-12-09 | 6bf25ea | .claude/settings.local.json.example | adapted | deny moved to settings.json; broad `cat`, `find`, `git branch:*`, `Read(//Users/**)` removed; Figma and node entries kept |
| 2026-12-09 | 6bf25ea | .claude/hooks/template-sync-check.sh | adapted | background `git fetch template` taken; the local `master`/`main` loop and the explicit `TEMPLATE_DIR` stay (English) |
| 2026-12-09 | 6bf25ea | scripts/validate-skills.sh, scripts/test-push-guard.sh, scripts/vault-mirror.sh, scripts/brief-run.sh | taken | as is; push guard tests 239 PASS |
| 2026-12-09 | 6bf25ea | scripts/init.sh | adapted | NUL-safe `find -L`, skip `scripts/test-*.sh` and `migrations/`, `grep -c` fix, vault mirror in place of the symlink, `code_base_branch`/`release_branch` lines rewritten by key; iOS starter, Mintfile and wording rejected |
| 2026-12-09 | 6bf25ea | .claude/commands/design.init.md | adapted | vault mirror in place of the symlink; branch keys; no substitution in tests and migrations |
| 2026-12-09 | 6bf25ea | scripts/validate-specs.sh, scripts/spec_frontmatter.py, scripts/validate-specs.legacy-tasks | rejected | the local design validator stays: it checks the design schema (no `symbols`, design templates); the template validator checks `./ios`, ADRs and code task specs |
| 2026-12-09 | 6bf25ea | scripts/codex-review.sh, scripts/test-codex-review.sh, scripts/codex-adversarial.prompt, scripts/sharded-verify.sh | rejected | code review and Xcode test tooling (project rule); cross-vendor briefs go through `scripts/brief-run.sh` |
| 2026-12-09 | 6bf25ea | scripts/setup-tools.sh | rejected | template changes are about the Axiom plugin and the Codex CLI for code review |
| 2026-12-09 | 6bf25ea | specs/workflows/task-metrics.spec.md, specs/per-task/TASK-METRICS-TEMPLATE.md, scripts/validate-task-metrics.py | rejected | metrics schema needs code integration fields and metric blocks in the code examples; reconsider with a design adaptation |
| 2026-12-09 | 6bf25ea | .claude/skills/research, worklog, brief (SKILL.md, brief-template.md) | taken | as is; worklog names the vault-contract section by title |
| 2026-12-09 | 6bf25ea | .claude/skills/brief/bundles.md | adapted | design roles: level 4 analysis, figma-analyst, reviewers, handoff-author |
| 2026-12-09 | 6bf25ea | .claude/skills/template-sync (SKILL.md, migrations/) | adapted | upstream from the "Who is upstream" table; drill skip without a Figma file; migration note taken as is |
| 2026-12-09 | 6bf25ea | .claude/skills/run-task, review-pipeline, anti-slop, versioning | adapted | design pipeline: Design Lead steps 0-9, design reviewers, text signs S-17..S-20 of `critique.spec.md` §6, DS library versioning |
| 2026-12-09 | 6bf25ea | .claude/skills/spec-author, decomposition, tdd-contract, codex-review, blast-radius, drift-check | rejected | code roles and artifacts (project rule, earlier rows of 834f7f7); `/design.drift` covers drift-check |
| 2026-12-09 | 6bf25ea | .claude/skills/domain-* (12 iOS skills) | rejected | no iOS domain specs; 13 design `domain-<n>` skills added from the template body with design triggers |
| 2026-12-09 | 6bf25ea | .claude/agents/coder.md, reviewer-slop.md | rejected | code roles; text signs live in `reviewer-ux-copy` and the skill `anti-slop` |
| 2026-12-09 | 6bf25ea | .claude/agents/README.md, project agents | adapted | `model:` line in each agent (design-lead opus, others sonnet), return block of `LOADER.md`, placeholders replaced by spec references; Design Lead runs in the main session through `run-task` (assumption A2) |
| 2026-12-09 | 6bf25ea | .claude/skills/README.md | adapted | design skill table |
| 2026-12-09 | 6bf25ea | .claude/commands/template-sync.md | taken (deleted) | replaced by the skill `template-sync` (Part C) |
| 2026-12-09 | 6bf25ea | specs/core/workspace.spec.md | adapted | key block: `code_base_branch: main`, `release_branch: main` (A1), `second_vendor_allowed: yes` (operator), `agent_common_rules`, `assumptions_log`, `pr_merge_check: none`, `pr_merge_method: merge`; `./ios` layout rejected |
| 2026-12-09 | 6bf25ea | specs/core/git-policy.spec.md | adapted | hook description, PR-only finish, `pr_merge_check` section, force-with-lease on own branch; Xcode and gitflow parts rejected |
| 2026-12-09 | 6bf25ea | specs/core/vault-contract.spec.md | adapted | read-only specs mirror in place of the symlink; zone table split |
| 2026-12-09 | 6bf25ea | specs/core/project.spec.md | rejected | C-15, C-16 text and version 1.0.1 do not apply: the design Constitution D-01..D-14 has no C-15/C-16 and no version line; the Tier 2 rule is in `decision-gates.spec.md`, the return block in `LOADER.md`; code DoD lines rejected |
| 2026-12-09 | 6bf25ea | specs/core/commits.spec.md, specs/core/architecture.spec.md | rejected | commits: the design spec already uses `<PROJECT_PREFIX>`; architecture is code only |
| 2026-12-09 | 6bf25ea | specs/LOADER.md | adapted | load model (CLAUDE.md, skill list, on demand), roles, return block with Blocker and Policy risks, validate-skills section; the design schema stays (no `symbols`, design paths) |
| 2026-12-09 | 6bf25ea | specs/INDEX.md | adapted | reroute-limits row; task-modes and template-sync no longer always loaded; vault-contract purpose |
| 2026-12-09 | 6bf25ea | specs/workflows/reroute-limits.spec.md | adapted | owner design-lead; failed check = audit, validator or gate; review rounds stay in review-pipeline |
| 2026-12-09 | 6bf25ea | specs/workflows/decision-gates.spec.md, clarify.spec.md | adapted | search, assumption, question; assumptions log; another member's zone; the only Tier 2 list; brief and Tier 2; Figma drift and BREAKS rows rejected (design has its own) |
| 2026-12-09 | 6bf25ea | specs/workflows/team-dispatch.spec.md, review-pipeline.spec.md | adapted | model levels by the common rules, return block, at most 3 subagents; the Axiom reviewer table rejected, the design reviewer table stays |
| 2026-12-09 | 6bf25ea | specs/workflows/task-modes.spec.md, template-sync.spec.md, handoff-quality.spec.md | adapted | step table pointer to `run-task`; migration notes step, journal creation, validate-skills, vault mirror; G7 mirror line; risky-domain networking row rejected |
| 2026-12-09 | 6bf25ea | specs/workflows/checkpoint.spec.md, agent-log.spec.md, verify.spec.md, per-task/README.md | rejected | task-metrics snapshots (rejected above) and code references |
| 2026-12-09 | 6bf25ea | specs/domain/*, absent workflows (anti-slop, gitflow, blast-radius, codex-review, decomposition, disagreement, parallel-dispatch, spec-authoring, task-workflow, tdd-contract), per-task SECURITY-CHECKLIST, STORY-TEMPLATE, ADR-TEMPLATE, docs/adr/README.md | rejected | code only (earlier rows of 834f7f7); `A11Y-PRIVACY-CHECKLIST.md` and DDRs are the design counterparts |
| 2026-12-09 | 6bf25ea | .specify/, speckit commands, tech-lead, spec-author and reviewer-* agents, bootstrap/examples feature-spec and plan | taken (absent) | Part C: none of these paths exists here |
| 2026-12-09 | 6bf25ea | bootstrap/, README.md | adapted | README: skills, scripts, vault mirror; bootstrap iOS starter and code examples rejected |
| 2026-12-09 | 6bf25ea | CLAUDE.md | adapted | eight template sections; project block, zone table (with the mirror row), hard rules, commands kept; 7,906 bytes |
| 2026-12-09 | 6bf25ea | drills/ | rejected | drill skipped: no `./ios`, and the workspace has no Figma file yet (uninitialized template) |
| 2026-12-09 | 6bf25ea | placeholders | open | init placeholders stay: this repository is the design template; `validate-specs.sh` prints `workspace not configured` by design |
