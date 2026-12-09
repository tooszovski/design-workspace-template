---
name: git-policy
layer: core
purpose: What not to commit, branches, rebase, push rules in a design workspace
always_loaded: true
owner: design-lead
---

# Git Policy

The workspace repository stores **rules and specs**, not designs. Everything heavy or generated stays out of git.

## Never commit

| What | Why |
|---|---|
| `CLAUDE.md`, `AGENTS.md`, `.cursorrules` | agent instructions, not project artifacts |
| `*-plan.md`, `*-scratch.md` | session scratch files |
| `.mcp.json` | contains credentials; only `.mcp.json.example` is committed |
| `.figma-cache/` | Figma exports that go stale within hours |
| `exports/assets/**` | binaries, regenerated from Figma |
| `*.png`, `*.jpg`, `*.fig`, `*.sketch` | designs and mockups — they live in Figma |
| `.claude/settings.local.json` | personal settings |
| `.DS_Store`, `*.log` | noise |

Exception: `exports/tokens/**` is committed when init chose to version tokens in this repository.

## Branches

| Branch | Role |
|---|---|
| `<RELEASE_BRANCH>` (`release_branch` in `core/workspace.spec.md`) | stable rules; new projects are cut from here |
| `<INTEGRATION_BRANCH>` (`code_base_branch` in `core/workspace.spec.md`) | integration of spec changes; the base of every PR |
| `design/<PROJECT_PREFIX>-NNN-<slug>` | work on a task |
| `ds/<slug>` | design-system changes |

## Rules

- **Rebase, not merge commits** when pulling `<INTEGRATION_BRANCH>` into a working branch. Spec history should read linearly.
- **Push your own branches only.** `<INTEGRATION_BRANCH>`, `<RELEASE_BRANCH>`, and tags are pushed by a human. The `.claude/hooks/git-push-guard.sh` hook is the safety net: it blocks pushes of protected branches (`main`, `master`, `develop`, plus `code_base_branch` and `release_branch`) and tags to any remote, `git merge` and `git pull` on a protected branch except a fast-forward (`--ff-only`) from its upstream, and `gh pr merge`. Server branch protection is the real barrier. Hook tests: `scripts/test-push-guard.sh`.
- **Every change ends as a PR into `<INTEGRATION_BRANCH>`; a human merges it.** No local merge into a protected branch.
- **No `--force`** on shared branches. On your own branch, only `--force-with-lease` and only if nobody else has it. `permissions.deny` in `.claude/settings.json` blocks `git push --force` and `git push -f`.
- Changing `core/*.spec.md` warrants its own commit and a clear message — every agent reads those files.

## PR merge by an agent (`pr_merge_check`)

The default is `pr_merge_check: none` in `core/workspace.spec.md`: a human merges, and the hook blocks `gh pr merge`. A project that lets the coordinator merge writes the path of a project script into the key. Then the hook lets through only one simple command `gh pr merge <PR> --<pr_merge_method> --match-head-commit <sha>` from the main session, after the script exits 0. The script returns 0 only when an independent review is GREEN for exactly that head SHA and every project gate passes. `glab mr merge`, a merge through `gh api`, and a merge inside a wrapper are always blocked.

## What to do with binaries

If an export needs to reach engineering, route it through `<CODE_REPO_PATH>` or file sharing, not through this repository. Assets in git turn a workspace clone into gigabytes within six months.

## Cross-refs

- core/commits.spec.md — message format
- core/workspace.spec.md — what lives where
