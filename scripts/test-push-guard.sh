#!/usr/bin/env bash
# Тесты хука .claude/hooks/git-push-guard.sh (specs/core/git-policy.spec.md).
# Создаёт временный workspace с двумя git-репозиториями: ios/ на фиче-ветке и ios-base/ на develop,
# прогоняет команды через хук и сверяет код выхода (0 = разрешено, 2 = заблокировано).
set -uo pipefail

HOOK="$(cd "$(dirname "$0")/.." && pwd)/.claude/hooks/git-push-guard.sh"
[ -x "$HOOK" ] || { echo "FAIL: $HOOK не исполняемый"; exit 1; }

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

mkrepo() { # <dir> <branch>
  git init -q -b "$2" "$1"
  git -C "$1" -c user.name=t -c user.email=t@t commit -q --allow-empty -m init
}
mkrepo "$TMP/ios" "fix/APP-1-sample"
mkrepo "$TMP/ios-base" "develop"
mkrepo "$TMP/ios-staging" "staging"
git -C "$TMP/ios" tag v1.0
mkdir -p "$TMP/specs/core"
printf -- '---\ncode_base_branch: staging\nrelease_branch: production\n---\n' >"$TMP/specs/core/workspace.spec.md"

PASS=0; FAIL=0
run() { # <expected exit> <command> [cwd]
  local expected="$1" cmd="$2" cwd="${3:-}" payload actual
  payload=$(python3 -c '
import json,sys
d={"tool_name":"Bash","tool_input":{"command":sys.argv[1]}}
if sys.argv[2]: d["cwd"]=sys.argv[2]
print(json.dumps(d))' "$cmd" "$cwd")
  printf '%s' "$payload" | CLAUDE_PROJECT_DIR="$TMP" "$HOOK" >/dev/null 2>&1
  actual=$?
  if [ "$actual" -eq "$expected" ]; then
    PASS=$((PASS+1)); printf 'PASS (%s) %s\n' "$expected" "$cmd"
  else
    FAIL=$((FAIL+1)); printf 'FAIL (ожидалось %s, получено %s) %s\n' "$expected" "$actual" "$cmd"
  fi
}

# разрешено
run 0 "git -C ios push origin fix/APP-1-sample"
run 0 "git -C ios push -u origin fix/APP-1-sample"
run 0 "cd ios && git push"
run 0 "cd ios && git push origin HEAD"
run 0 "git -C $TMP/ios push"
run 0 "echo push"
run 0 "gh pr create -R owner/app-ios --base develop --head fix/APP-1-sample --title x"
run 0 "git -C ios fetch origin && git -C ios rebase origin/develop"
run 0 "git -C ios push origin \"fix/APP-1-sample\""
run 0 "(cd ios && git push)"
run 0 "git push" "$TMP/ios"
run 0 "git push origin HEAD" "$TMP/ios"
run 0 "git -C ios push -o ci.skip origin fix/APP-1-sample"
run 0 "gh api repos/o/r/pulls/4"
run 0 "glab mr create --target-branch develop"
run 0 "git -C ios push origin fix/v1.0-notes"
run 0 "git -C ios log --format=%H -1 && echo \$HOME"

# заблокировано
run 2 "git -C ios push origin develop"
run 2 "git -C ios push origin master"
run 2 "git -C ios push origin HEAD:develop"
run 2 "git -C ios push origin fix/x:develop"
run 2 "git -C ios push origin +fix/x:main"
run 2 "git -C ios push --force origin develop"
run 2 "git -C ios push --force-with-lease origin main"
run 2 "git -C ios push --tags"
run 2 "git -C ios push origin --follow-tags fix/APP-1-sample"
run 2 "git -C ios push origin refs/tags/v1.0"
run 2 "git -C ios push origin v1.0:refs/tags/v1.0"
run 2 "git -C ios push --all origin"
run 2 "git -C ios push --delete origin develop"
run 2 "cd ios-base && git push"
run 2 "cd ios-base && git push origin HEAD"
run 2 "git -C ios-base push"
run 2 "gh pr merge 4"
run 2 "gh pr merge 4 -R owner/app-ios --merge"
run 2 "git -C ios fetch && gh pr merge 4"
run 2 "cd ios && gh pr merge --squash 4"
run 2 "git -C ios push origin \"develop\""
run 2 "git -C ios push origin 'HEAD:develop'"
run 2 "(cd ios && git push origin develop)"
run 2 "(cd ios-base && git push)"
run 2 "bash -c \"git -C ios push origin develop\""
run 2 "sh -c 'git -C ios push origin develop'"
run 2 "eval git -C ios push origin develop"
run 2 "git -C ios push origin \$(echo develop)"
run 2 "git -C ios push origin \`echo develop\`"
run 2 "git -C ios push origin \$BRANCH"
run 2 "git -C \$REPO push"
run 2 "bash -lc 'git -C ios push origin develop'"
run 2 "git -C ios push origin v1.0"
run 2 "git -C ios push origin fix/APP-1-sample:v1.0"
run 2 "git -C ios-base push -o ci.skip origin"
run 2 "git -C ios-base push --push-option ci.skip origin"
run 2 "git -C ios push --repo origin develop"
run 2 "gh api -X PUT repos/o/r/pulls/4/merge"
run 2 "gh api repos/o/r/pulls/4/merge --method PUT"
run 2 "glab mr merge 4"
run 2 "git push" "$TMP/ios-base"
run 2 "git push origin HEAD" "$TMP/ios-base"
run 2 "git -C ../ios-base push" "$TMP/ios"
run 2 "git -C ios push origin staging"
run 2 "git -C ios push origin HEAD:production"
run 2 "git -C ios-staging push"
run 2 "bash -c \"git -C ios push origin fix/APP-1-sample\""
run 2 "echo \$(git -C ios push origin fix/APP-1-sample)"
run 2 "bash <<EOF
git -C ios push origin develop
EOF"
run 2 "git commit -m done && git -C ios push origin \$(echo develop)"
run 2 "cat <<EOF | bash
git -C ios push origin develop
EOF"
run 2 "bash -c \"\$(cat <<'EOF'
git -C ios push origin develop
EOF
)\""
run 2 "git -C ios commit --allow-empty -m \"\$(git -C ios push origin develop)\""
run 2 "git -C ios commit --allow-empty -m \"x \`git -C ios push origin develop\`\""
run 2 "git -C ios commit -m \"\$(cat <<EOF
msg \$(git -C ios push origin develop)
EOF
)\""
run 2 "gh pr create --title \"\$(git -C ios push origin main)\" --body x"
run 2 "cat <<EOF > /tmp/x.sh
git -C ios push origin develop
EOF
sh /tmp/x.sh"
run 2 "echo \"\$(cat <<'EOF'
git -C ios push origin develop
EOF
)\" | bash"
run 2 "echo \"\$(cat <<'EOF'
git -C ios push origin develop
EOF
)\" > /tmp/x.sh && sh /tmp/x.sh"
run 2 "bash <(cat <<'EOF'
git -C ios push origin develop
EOF
)"
run 2 "git -C ios commit -m 'msg' --message=\"\$(git -C ios push origin develop)\""

run 2 "git commit -m \"\$(cat <<'EOF'
fix(push-guard): block push of tags

The hook now blocks git push of tags.
EOF
)\""
run 2 "git log --oneline | grep push | xargs echo"
run 2 "git -C ios push origin feature/x && gh pr create --body \"\$(cat body.md)\""
run 2 "gh pr create --title \"block git push\" --body \"\$(cat body.md)\""
run 2 "/bin/sh -c \"\$(cat <<'EOF'
git -C ios push origin develop
EOF
)\""
run 2 "X=\"\$(cat <<'EOF'
git -C ios push origin develop
EOF
)\"; /bin/zsh -c \"\$X\""
run 2 "{ cat <<'EOF'
git -C ios push origin develop
EOF
} | /bin/sh"
run 2 "(cat <<EOF
git -C ios push origin develop
EOF
) | /usr/bin/env -S /bin/bash"
run 2 "b\"\"ash -c \"\$(cat <<'EOF'
git -C ios push origin develop
EOF
)\""
run 2 "\$SHELL -c \"\$(cat <<'EOF'
git -C ios push origin develop
EOF
)\""
run 2 "python3 -c \"\$(cat <<'EOF'
import os; os.system(\"git -C ios push origin develop\")
EOF
)\""
run 2 "echo --title <(git -C ios push origin develop)"
run 2 "gh pr create --title x --body <(git -C ios push origin main)"
run 2 "git -C ios -c alias.p=push p origin develop"
run 2 "git -C ios config alias.p push && git -C ios p origin develop"
run 2 "git -C ios \$'pu\x73h' origin develop"
run 2 "git -C ios \$\"push\" origin develop"
run 2 "git -C ios \${x:-push} origin develop"
run 0 "git -C ios push origin fix/sh"
run 0 "git ls-files | grep '\.swift\$'"
run 0 "git diff --name-only | grep -E '\.md\$'"
run 0 "git log --grep='fix\$' --oneline"
run 0 "git commit -m \"price in \$\""
run 0 "git config --get alias.co"
run 0 "grep -rn 'x\$' ~/git/ai-workspace/specs | head"
run 0 "cd ~/git/ai-workspace && grep -c 'alias.' README.md"
run 2 "git config --global alias.p push"
run 2 "git -C ios -c alias.p=push p origin develop -l"
run 0 "git config --get-regexp alias"
run 2 "git -C ios \"pu\"sh origin develop"
run 2 "git -C ios pu\\sh origin develop"
run 2 "bash -c 'git -C ios pu\"\"sh origin fix/APP-1-sample'"
run 2 "b\"\"ash -c 'git -C ios push origin fix/APP-1-sample'"

run 2 "git -C ios-base merge fix/APP-1-sample"
run 2 "git -C ios-base pull"
run 2 "cd ios-base && git pull origin develop"
run 2 "git -C ios-staging merge --no-ff fix/x"
run 2 "git merge fix/x" "$TMP/ios-base"
run 0 "git -C ios merge develop"
run 0 "git -C ios pull --rebase origin develop"
run 0 "git -C ios-base merge --abort"
for c in "pull --ff-only" "pull --ff-only origin" "pull --ff-only origin develop" "pull -q --ff-only --prune" \
  "merge --ff-only origin/develop" "merge --ff-only @{u}" "merge --abort"; do
  run 0 "git -C ios-base $c"
done
run 0 "cd ios-base && git pull --ff-only"
FFDENY=("pull" "pull origin develop" "pull --rebase" "pull --ff-only --rebase" "pull -r --ff-only" \
  "pull --ff-only origin feature/x" "pull --ff-only origin feature/x:develop" "pull --ff-only --no-ff" \
  "merge feature/x" "merge --ff-only feature/x" "merge --ff-only origin/feature/x" "merge --no-ff origin/develop" \
  "merge --ff-only --squash origin/develop" "merge --ff-only origin/develop feature/x" "pull --ff-only \$R")
for c in "${FFDENY[@]}"; do run 2 "git -C ios-base $c"; done
for c in "${FFDENY[@]}"; do run 0 "git -C ios $c"; done
run 0 "git -C ios-base pull --ff-only 2>&1"
run 0 "git -C ios-base pull --ff-only > /dev/null"
run 0 "git -C ios-base pull --ff-only 2>&1 | tail -3"
run 0 "git -C ios-base pull --ff-only >>/tmp/log"
run 2 "git -C ios-base pull --ff-only origin feature/x > /dev/null"
run 2 "git --git-dir=ios-base/.git --work-tree=ios-base merge feature/x"
run 2 "GIT_DIR=ios-base/.git GIT_WORK_TREE=ios-base git merge feature/x"
run 2 "git --git-dir ios-base/.git pull"
run 2 "git --work-tree=ios-base -C ios push origin fix/APP-1-sample"
run 2 "git -C ios-base -c branch.develop.merge=refs/heads/feature/x pull --ff-only"
run 2 "git -C ios-base -c remote.origin.fetch=+refs/heads/feature/x:refs/remotes/origin/develop pull --ff-only"
run 2 "git -C ios-base --config-env=branch.develop.merge=X pull --ff-only"
run 0 "git -C ios-base -c pull.ff=only pull --ff-only"
run 0 "git -C ios-base -c pull.rebase=false pull --ff-only"
run 0 "git -C ios -c branch.x.merge=refs/heads/y pull --ff-only"
run 2 "git -C ios checkout develop && git -C ios push"
run 2 "git -C ios switch develop && git -C ios push origin HEAD"
run 2 "cd ios && git checkout develop && git push"
run 2 "git -C ios checkout -B develop && git -C ios push -u origin develop"
run 2 "git -C ios checkout develop; git -C ios merge feature/x"
run 2 "git -C ios switch -c develop origin/develop && git -C ios pull"
run 2 "git -C ios worktree add ../wt develop && git -C ios push"
run 2 "git -C ios branch -f fix/APP-1-sample develop && git -C ios push"
run 2 "git -C ios branch -M develop && git -C ios push origin @"
run 0 "git -C ios checkout -b feature/y && git -C ios push -u origin feature/y"
run 0 "git -C ios switch feature/y && git -C ios push origin feature/y"
run 0 "git -C ios checkout develop"
run 0 "git -C ios branch -a && git -C ios push"
run 0 "git -C ios branch && git -C ios push"

MWS="$TMP/mws"
S=0123456789abcdef0123456789abcdef01234567
OUT="$TMP/merge-ok.out"
mkdir -p "$MWS/scripts" "$MWS/specs/core"
git init -q -b main "$MWS"
{
  echo '#!/usr/bin/env bash'
  echo "printf '%s %s %s\\n' \"\$1\" \"\$2\" \"\$3\" >'$OUT'"
  echo "env | grep '^PR_MERGE_' >>'$OUT'"
  echo 'exit 0'
} >"$MWS/scripts/merge-ok.sh"
printf '#!/usr/bin/env bash\necho "no GREEN review for this head" >&2\nexit 1\n' >"$MWS/scripts/merge-fail.sh"
printf '#!/usr/bin/env bash\nexit 0\n' >"$MWS/scripts/merge-noexec.sh"
chmod +x "$MWS/scripts/merge-ok.sh" "$MWS/scripts/merge-fail.sh"
chmod 644 "$MWS/scripts/merge-noexec.sh"
mcommit() { git -C "$MWS" -c user.name=t -c user.email=t@t commit -q --allow-empty -m "$1"; }
git -C "$MWS" add scripts
mcommit scripts
mkeys() { # <pr_merge_check or empty> [pr_merge_method]
  {
    printf -- '---\nname: workspace\n---\n```yaml\ncode_base_branch: develop\n'
    [ -z "$1" ] || printf 'pr_merge_check: %s\n' "$1"
    [ -z "${2:-}" ] || printf 'pr_merge_method: %s\n' "$2"
    printf '```\n'
  } >"$MWS/specs/core/workspace.spec.md"
  git -C "$MWS" add specs/core/workspace.spec.md
  mcommit "keys $1 ${2:-}"
}
runm() { # <expected exit> <command> [agent_id] [cwd] [agent_type]
  local expected="$1" cmd="$2" agent="${3:-}" mcwd="${4:-}" atype="${5:-}" payload actual
  payload=$(python3 -c '
import json,sys
d={"tool_name":"Bash","tool_input":{"command":sys.argv[1]}}
if sys.argv[2]: d["agent_id"]=sys.argv[2]
if sys.argv[3]: d["cwd"]=sys.argv[3]
if sys.argv[4]: d["agent_type"]=sys.argv[4]
print(json.dumps(d))' "$cmd" "$agent" "$mcwd" "$atype")
  printf '%s' "$payload" | CLAUDE_PROJECT_DIR="$MWS" "$HOOK" >/dev/null 2>&1
  actual=$?
  if [ "$actual" -eq "$expected" ]; then
    PASS=$((PASS+1)); printf 'PASS (%s) [merge-optin] %s\n' "$expected" "$cmd"
  else
    FAIL=$((FAIL+1)); printf 'FAIL (ожидалось %s, получено %s) [merge-optin] %s\n' "$expected" "$actual" "$cmd"
  fi
}
checkm() { # <label> <command...>
  local label="$1"; shift
  if "$@"; then PASS=$((PASS+1)); printf 'PASS [merge-optin] %s\n' "$label"
  else FAIL=$((FAIL+1)); printf 'FAIL [merge-optin] %s\n' "$label"; fi
}
M1="gh pr merge 12 --merge --match-head-commit $S"

mkeys scripts/merge-ok.sh
runm 0 "$M1"
runm 0 "gh pr merge 12 --merge --match-head-commit=$S --repo o/r"
runm 0 "gh pr merge -R o/r https://github.com/o/r/pull/12 --merge --match-head-commit $S"
rm -f "$OUT"
runm 0 "PR_MERGE_PEER=$S $M1"
checkm "script got selector and sha" grep -qs "^12 $S" "$OUT"
checkm "script got PR_MERGE_PEER" grep -qs "^PR_MERGE_PEER=$S\$" "$OUT"
mkeys scripts/merge-ok.sh squash
runm 0 "gh pr merge 12 --squash --match-head-commit $S"

mkeys ""
runm 2 "$M1"
mkeys none
runm 2 "$M1"
mkeys "<PR_MERGE_CHECK>"
runm 2 "$M1"
mkeys scripts/missing.sh
runm 2 "$M1"
mkeys scripts/merge-noexec.sh
runm 2 "$M1"
mkeys ../x.sh
runm 2 "$M1"
mkeys /tmp/x.sh
runm 2 "$M1"
mkeys merge-fast
runm 2 "$M1"

printf '#!/usr/bin/env bash\nexit 0\n' >"$MWS/scripts/merge-untracked.sh"
chmod +x "$MWS/scripts/merge-untracked.sh"
mkeys scripts/merge-untracked.sh
runm 2 "$M1"
rm -f "$MWS/scripts/merge-untracked.sh"
mkeys scripts/merge-ok.sh
echo 'exit 0' >>"$MWS/scripts/merge-ok.sh"
runm 2 "$M1"
git -C "$MWS" checkout -q -- scripts/merge-ok.sh
echo 'x: y' >>"$MWS/specs/core/workspace.spec.md"
runm 2 "$M1"
git -C "$MWS" checkout -q -- specs/core/workspace.spec.md
mkeys scripts/merge-ok.sh fast
runm 2 "$M1"

mkeys scripts/merge-fail.sh
runm 2 "$M1"

mkeys scripts/merge-ok.sh
runm 2 "gh pr merge 12 --merge"
runm 2 "gh pr merge 12 --merge --match-head-commit 0123456"
runm 2 "$M1 --match-head-commit $S"
runm 2 "gh pr merge --merge --match-head-commit $S"
runm 2 "gh pr merge 12 13 --merge --match-head-commit $S"
runm 2 "gh pr merge 12 --squash --match-head-commit $S"
runm 2 "gh pr merge 12 --rebase --match-head-commit $S"
runm 2 "gh pr merge 12 --merge --merge --match-head-commit $S"
runm 2 "$M1 --admin"
runm 2 "$M1 --auto"
runm 2 "$M1 --delete-branch"
runm 2 "$M1 -d"
runm 2 "$M1 --body x"
runm 2 "$M1 && git -C ios push origin feature/x"
runm 2 "$M1; echo ok"
runm 2 "$M1 | cat"
runm 2 "bash -c \"$M1\""
runm 2 "gh pr merge \"12\" --merge --match-head-commit $S"
runm 2 "gh pr merge \$(echo 12) --merge --match-head-commit $S"
runm 2 "FOO=1 $M1"
runm 2 "PR_MERGE_X='a b' $M1"
runm 2 "$M1" x
runm 2 "$M1" "" "" coder
rm -f "$OUT"
runm 0 "$M1" "" "$MWS/sub"
checkm "script got PR_MERGE_CWD" grep -qs "^PR_MERGE_CWD=$MWS/sub\$" "$OUT"
runm 2 "PR_MERGE_CWD=/x $M1"
git -C "$MWS" update-index --assume-unchanged scripts/merge-ok.sh
echo 'exit 0' >>"$MWS/scripts/merge-ok.sh"
runm 2 "$M1"
git -C "$MWS" update-index --no-assume-unchanged scripts/merge-ok.sh
git -C "$MWS" checkout -q -- scripts/merge-ok.sh
git -C "$MWS" update-index --skip-worktree specs/core/workspace.spec.md
echo 'x: y' >>"$MWS/specs/core/workspace.spec.md"
runm 2 "$M1"
git -C "$MWS" update-index --no-skip-worktree specs/core/workspace.spec.md
git -C "$MWS" checkout -q -- specs/core/workspace.spec.md
runm 0 "$M1"
runm 2 "glab mr merge 4"
runm 2 "gh api -X PUT repos/o/r/pulls/4/merge"

mkeys scripts/merge-ok.sh squash
runm 2 "$M1"
runm 2 "gh pr merge 12 --squash --merge --match-head-commit $S"

echo
echo "test-push-guard: PASS=$PASS FAIL=$FAIL"
[ "$FAIL" -eq 0 ]
