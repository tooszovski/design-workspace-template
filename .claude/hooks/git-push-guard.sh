#!/usr/bin/env bash
# PreToolUse guard: блокирует push защищённых веток и тегов в ЛЮБОЙ remote, мерж PR/MR через gh и glab.
# Запрет по ref, а не по remote — см. specs/core/git-policy.spec.md. Хук — страховка, настоящий барьер — branch protection на сервере.
# Ветка определяется в репозитории, на который указывает команда (`git -C <dir>` или `cd <dir> &&`),
# относительные пути — от .cwd из payload, иначе от $CLAUDE_PROJECT_DIR. Тесты: scripts/test-push-guard.sh.
# Exit 2 = заблокировать вызов, stderr уходит обратно агенту.

set -uo pipefail

PROTECTED_DEFAULT="main master develop"
IFS=' ' read -r -a PROTECTED <<<"${GIT_PUSH_GUARD_PROTECTED:-$PROTECTED_DEFAULT}"
ROOT="${CLAUDE_PROJECT_DIR:-$PWD}"

WORKSPACE_SPEC="$ROOT/specs/core/workspace.spec.md"
if [ -f "$WORKSPACE_SPEC" ]; then
  while IFS= read -r value; do
    case "$value" in ""|*"<"*|*">"*) ;; *) PROTECTED+=("$value") ;; esac
  done < <(sed -n -E 's/^(code_base_branch|release_branch):[[:space:]]*([^[:space:]#]+).*/\2/p' "$WORKSPACE_SPEC" | tr -d "\"'\`")
fi

payload="$(cat)"

extract() {
  if command -v jq >/dev/null 2>&1; then
    printf '%s' "$payload" | jq -r "$1 // empty" 2>/dev/null
  else
    printf '%s' "$payload" | python3 -c "
import json,sys
try: d=json.load(sys.stdin)
except Exception: sys.exit(0)
for k in '${1}'.lstrip('.').split('.'):
    d = d.get(k) if isinstance(d, dict) else None
    if d is None: sys.exit(0)
print(d)
" 2>/dev/null
  fi
}

[ "$(extract '.tool_name')" = "Bash" ] || exit 0

command_line="$(extract '.tool_input.command')"
[ -n "$command_line" ] || exit 0

deny() {
  echo "ЗАБЛОКИРОВАНО git-push-guard: $1" >&2
  echo "Правило: агент пушит только фиче-ветки. Защищённые ветки (${PROTECTED[*]}), теги и мерж PR/MR — только человек." >&2
  echo "If this is a commit or PR text, write it to a file and use -F <file> or --body-file <file>." >&2
  echo "См. specs/core/git-policy.spec.md → ЖЕЛЕЗОБЕТОННОЕ ПРАВИЛО push." >&2
  exit 2
}

unquoted="$command_line"
unquoted="${unquoted//\"/}"; unquoted="${unquoted//\'/}"; unquoted="${unquoted//\\/}"
case "$unquoted" in
  *push*|*merge*|*pull*|*alias.*) ;;
  *) case "$command_line" in *"\$'"*|*'$"'*) ;; *) exit 0 ;; esac ;;
esac

payload_cwd="$(extract '.cwd')"

is_protected() {
  local ref="${1#+}"; ref="${ref##*:}"; ref="${ref#refs/heads/}"
  for p in "${PROTECTED[@]}"; do [ "$ref" = "$p" ] && return 0; done
  return 1
}

is_tag() {
  local name="${1#+}"
  [ -n "$name" ] || return 1
  git -C "$2" rev-parse -q --verify "refs/tags/$name" >/dev/null 2>&1
}

resolve_dir() {
  local d="$1"
  case "$d" in
    "~") d="$HOME" ;;
    "~/"*) d="$HOME/${d#\~/}" ;;
  esac
  case "$d" in /*) ;; *) d="$cwd/$d" ;; esac
  printf '%s' "$d"
}

branch_in() { git -C "$1" rev-parse --abbrev-ref HEAD 2>/dev/null || echo ''; }

ff_only_ok() {
  local kind="$1" br="$2" t ff=0 n=0 p1="" p2="" skip=0 remote_re='^[A-Za-z0-9._-]+$'
  local redir_re='^[0-9]*>>?$' redir_arg_re='^[0-9]*>>?[^[:space:]]+$'
  shift 2
  for t in "$@"; do
    if [ $skip -eq 1 ]; then skip=0; continue; fi
    if [[ "$t" =~ $redir_re ]]; then skip=1; continue; fi
    [[ "$t" =~ $redir_arg_re ]] && continue
    case "$t" in
      --ff-only) ff=1 ;;
      -q|--quiet|-v|--verbose|--progress|--no-progress) ;;
      -p|--prune|--no-rebase|--no-tags) [ "$kind" = "pull" ] || return 1 ;;
      -n|--stat|--no-stat) [ "$kind" = "merge" ] || return 1 ;;
      -*) return 1 ;;
      *)
        n=$((n+1))
        case $n in 1) p1="$t" ;; 2) p2="$t" ;; *) return 1 ;; esac ;;
    esac
  done
  [ $ff -eq 1 ] || return 1
  if [ "$kind" = "pull" ]; then
    [ $n -eq 0 ] && return 0
    [[ "$p1" =~ $remote_re ]] || return 1
    [ $n -eq 1 ] && return 0
    [ "$p2" = "$br" ]
    return
  fi
  [ $n -eq 1 ] || return 1
  case "$p1" in "@{u}"|"@{upstream}") return 0 ;; */*) ;; *) return 1 ;; esac
  [[ "${p1%%/*}" =~ $remote_re ]] && [ "${p1#*/}" = "$br" ]
}

workspace_key() {
  [ -f "$WORKSPACE_SPEC" ] || return 0
  sed -n -E "s/^$1:[[:space:]]*([^[:space:]#]+).*/\1/p" "$WORKSPACE_SPEC" | head -n 1 | tr -d "\"'\`"
}

merge_check="$(workspace_key pr_merge_check)"
case "$merge_check" in ""|none|*"<"*|*">"*) merge_check="" ;; esac

deny_merge() {
  echo "ЗАБЛОКИРОВАНО git-push-guard: gh pr merge: $1" >&2
  echo "Правило: агент мержит PR только при заданном pr_merge_check, одной простой командой, после проверки скрипта проекта." >&2
  echo "См. specs/core/git-policy.spec.md → Мерж PR агентом (pr_merge_check)." >&2
  exit 2
}

merge_optin_check() {
  local agent atype f wt hd method nl tab simple root_real dir_real t i n sel_count=0 method_count=0 sha_count=0 repo_count=0
  local selector="" sha="" repo="" err rc
  local -a words assigns
  agent="$(extract '.agent_id')"
  [ -z "$agent" ] || deny_merge "субагент (agent_id=$agent) не мержит PR"
  atype="$(extract '.agent_type')"
  [ -z "$atype" ] || deny_merge "субагент (agent_type=$atype) не мержит PR"
  nl=$'\n'; tab=$'\t'
  case "$command_line" in *"$nl"*|*"$tab"*|*$'\r'*) deny_merge "команда содержит перевод строки или табуляцию" ;; esac
  simple='^ *(PR_MERGE_[A-Z0-9_]+=[A-Za-z0-9._/@:-]+ +)*gh +pr +merge( +[A-Za-z0-9._/@:=-]+)+ *$'
  [[ "$command_line" =~ $simple ]] || deny_merge "нужна одна простая команда gh pr merge без кавычек, \$, подстановок, обёрток и составных частей; перед gh допустимы только PR_MERGE_*=<значение>"
  method="$(workspace_key pr_merge_method)"
  [ -n "$method" ] || method="merge"
  case "$method" in merge|squash|rebase) ;; *) deny_merge "pr_merge_method '$method' не равен merge, squash или rebase" ;; esac
  read -r -a words <<<"$command_line"
  n=${#words[@]}; i=0; assigns=()
  while [ $i -lt $n ]; do
    case "${words[$i]}" in
      PR_MERGE_CWD=*) deny_merge "PR_MERGE_CWD задаёт хук, не команда" ;;
      PR_MERGE_*=*) assigns+=("${words[$i]}") ;;
      *) break ;;
    esac
    i=$((i+1))
  done
  i=$((i+3))
  while [ $i -lt $n ]; do
    t="${words[$i]}"
    case "$t" in
      --merge|--squash|--rebase)
        [ "$t" = "--$method" ] || deny_merge "флаг $t не совпадает с pr_merge_method: $method"
        method_count=$((method_count+1)) ;;
      --match-head-commit)
        i=$((i+1)); [ $i -lt $n ] || deny_merge "у --match-head-commit нет SHA"
        sha="${words[$i]}"; sha_count=$((sha_count+1)) ;;
      --match-head-commit=*) sha="${t#*=}"; sha_count=$((sha_count+1)) ;;
      --repo|-R)
        i=$((i+1)); [ $i -lt $n ] || deny_merge "у $t нет owner/name"
        repo="${words[$i]}"; repo_count=$((repo_count+1)) ;;
      --repo=*) repo="${t#*=}"; repo_count=$((repo_count+1)) ;;
      -*) deny_merge "флаг $t не разрешён" ;;
      *)
        if [[ "$t" =~ ^[0-9]+$ ]] || [[ "$t" =~ ^https://[A-Za-z0-9.-]+(/[A-Za-z0-9._-]+)+/pull/[0-9]+$ ]]; then
          selector="$t"; sel_count=$((sel_count+1))
        else
          deny_merge "аргумент $t не номер PR и не URL с /pull/"
        fi ;;
    esac
    i=$((i+1))
  done
  [ $sel_count -eq 1 ] || deny_merge "нужен ровно один номер или URL PR (сейчас $sel_count)"
  [ $method_count -eq 1 ] || deny_merge "нужен ровно один флаг --$method (сейчас $method_count)"
  [ $sha_count -eq 1 ] || deny_merge "нужен ровно один --match-head-commit <sha> (сейчас $sha_count)"
  [[ "$sha" =~ ^[0-9a-fA-F]{40}$ ]] || deny_merge "SHA '$sha' не 40 hex-символов"
  [ $repo_count -le 1 ] || deny_merge "--repo указан $repo_count раз"
  [ -z "$repo" ] || [[ "$repo" =~ ^[A-Za-z0-9._-]+/[A-Za-z0-9._-]+$ ]] || deny_merge "--repo '$repo' не owner/name"
  case "$merge_check" in
    /*|"~"*) deny_merge "pr_merge_check '$merge_check' — нужен относительный путь от корня workspace" ;;
    *..*) deny_merge "pr_merge_check '$merge_check' содержит .." ;;
  esac
  [[ "$merge_check" =~ ^[A-Za-z0-9._/-]+$ ]] || deny_merge "pr_merge_check '$merge_check' содержит недопустимые символы"
  [ -f "$ROOT/$merge_check" ] && [ ! -L "$ROOT/$merge_check" ] || deny_merge "скрипт pr_merge_check '$merge_check' не найден или это ссылка"
  [ -x "$ROOT/$merge_check" ] || deny_merge "скрипт pr_merge_check '$merge_check' не исполняемый"
  root_real="$(cd "$ROOT" && pwd -P)"
  dir_real="$(cd "$ROOT/$(dirname "$merge_check")" && pwd -P)"
  case "$dir_real" in "$root_real"|"$root_real"/*) ;; *) deny_merge "скрипт pr_merge_check '$merge_check' вне корня workspace" ;; esac
  git -C "$ROOT" ls-files --error-unmatch -- "$merge_check" >/dev/null 2>&1 || deny_merge "скрипт pr_merge_check '$merge_check' не под git"
  git -C "$ROOT" ls-files --error-unmatch -- specs/core/workspace.spec.md >/dev/null 2>&1 || deny_merge "specs/core/workspace.spec.md не под git"
  for f in "$merge_check" specs/core/workspace.spec.md; do
    wt="$(git -C "$ROOT" hash-object -- "$f" 2>/dev/null)"
    hd="$(git -C "$ROOT" rev-parse -q --verify "HEAD:$f" 2>/dev/null)"
    [ -n "$wt" ] && [ "$wt" = "$hd" ] || deny_merge "файл $f отличается от HEAD — закоммить изменения"
  done
  err="$(cd "$ROOT" && env ${assigns[@]+"${assigns[@]}"} "PR_MERGE_CWD=$payload_cwd" "./$merge_check" "$selector" "$sha" "$repo" 2>&1 >/dev/null </dev/null)"
  rc=$?
  [ $rc -eq 0 ] || deny_merge "скрипт $merge_check вернул $rc: $(printf '%s\n' "$err" | head -n 1)"
  return 0
}

word_push='(^|[^[:alnum:]_./-])push([^[:alnum:]_./-]|$)'
indirect='(^|[^[:alnum:]_])(bash|sh|zsh|dash|ksh)[[:space:]]+(-[[:alnum:]]*[[:space:]]+)*-[[:alnum:]]*c|(^|[^[:alnum:]_./-])(/[^[:space:]/]+)*/?(bash|sh|zsh|dash|ksh)([[:space:]]|$)|(^|[^[:alnum:]_])(eval|xargs|source|exec)([^[:alnum:]_]|$)|\$\(|`|[<>]\('
word_git='(^|[^[:alnum:]_.-])git([^[:alnum:]_.-]|$)'
if [[ "$unquoted" =~ $word_git ]] && [[ "$unquoted" =~ $word_push ]] && [[ "$unquoted" =~ $indirect ]]; then
  deny "git push через shell-обёртку, eval, подстановку команды не проверяется — пиши push одной прямой командой с явным ref"
fi

# Разбиваем составные команды: && || ; | & ( ) и переводы строк; кавычки и экранирование убираем
normalized="$command_line"
for sep in '&&' '||' ';' '|' '&' '(' ')' '{ ' ' }'; do normalized="${normalized//"$sep"/$'\n'}"; done
normalized="${normalized//\"/}"; normalized="${normalized//\'/}"; normalized="${normalized//\\/}"

cwd="$ROOT"
branch_changed=0
if [ -n "$payload_cwd" ]; then cwd="$(resolve_dir "$payload_cwd")"; fi

while IFS= read -r segment; do
  [ -n "${segment// /}" ] || continue
  # shellcheck disable=SC2206
  read -r -a tokens <<<"$segment"
  [ ${#tokens[@]} -gt 0 ] || continue

  # cd <dir> — запоминаем рабочую директорию для следующих сегментов
  if [ "${tokens[0]}" = "cd" ]; then
    if [ ${#tokens[@]} -ge 2 ]; then cwd="$(resolve_dir "${tokens[1]}")"; else cwd="$HOME"; fi
    continue
  fi

  # gh pr merge, glab mr merge, мерж через API — мержит человек
  saw_gh=0; saw_pr=0; saw_api=0; saw_glab=0; saw_mr=0
  for tok in "${tokens[@]}"; do
    case "$tok" in
      gh|*/gh) saw_gh=1 ;;
      glab|*/glab) saw_glab=1 ;;
      pr) [ $saw_gh -eq 1 ] && saw_pr=1 ;;
      mr) [ $saw_glab -eq 1 ] && saw_mr=1 ;;
      api) [ $saw_gh -eq 1 ] || [ $saw_glab -eq 1 ] && saw_api=1 ;;
      merge)
        if [ $saw_pr -eq 1 ]; then
          [ -n "$merge_check" ] || deny "gh pr merge запрещён — PR мержит человек"
          merge_optin_check
        fi
        [ $saw_mr -eq 1 ] && deny "glab mr merge запрещён — MR мержит человек" ;;
      *pulls/*/merge*|*merge_requests/*/merge*)
        [ $saw_api -eq 1 ] && deny "мерж PR/MR через API ($tok) запрещён — мержит человек" ;;
    esac
  done

  alias_read=0; saw_config=0
  for tok in "${tokens[@]}"; do
    case "$tok" in
      config) saw_config=1 ;;
      --get|--get-all|--get-regexp|--list|-l) [ $saw_config -eq 1 ] && alias_read=1 ;;
    esac
  done
  saw_git=0; saw_push=0; saw_sub=0; sub=""; sub_idx=0; git_cfg=""; refs=(); repo_opt=0; repo_dir="$cwd"; i=0
  while [ $i -lt ${#tokens[@]} ]; do
    tok="${tokens[$i]}"
    case "$tok" in
      git|*/git) saw_git=1 ;;
      -C)
        if [ $saw_git -eq 1 ] && [ $saw_push -eq 0 ] && [ $((i+1)) -lt ${#tokens[@]} ]; then
          repo_dir="$(resolve_dir "${tokens[$((i+1))]}")"
        fi
        i=$((i+1)) ;;
      -c)
        if [ $saw_git -eq 1 ] && [ $saw_sub -eq 0 ]; then
          case "${tokens[$((i+1))]:-}" in pull.rebase=*|pull.ff=*) ;; *) git_cfg="${tokens[$((i+1))]:-}" ;; esac
        fi
        if [ $saw_git -eq 1 ] && [ $saw_push -eq 0 ] && [ $alias_read -eq 0 ]; then
          case "${tokens[$((i+1))]:-}" in *alias.*) deny "git alias (${tokens[$((i+1))]}) не проверяется — вызывай git-команду напрямую, без alias" ;; esac
        fi
        i=$((i+1)) ;;                       # git -c key=val push ...
      push) [ $saw_git -eq 1 ] && saw_push=1 ;;
      *)
        if [ $saw_git -eq 1 ] && [ $saw_push -eq 0 ] && [ $alias_read -eq 0 ]; then
          case "$tok" in *alias.*) deny "git alias ($tok) не проверяется — вызывай git-команду напрямую, без alias" ;; esac
        fi
        if [ $saw_git -eq 1 ] && [ $saw_push -eq 0 ] && [ $saw_sub -eq 0 ]; then
          case "$tok" in
            -*) ;;
            *'$'*) deny "git-подкоманда с переменной ($tok) не проверяется — пиши подкоманду явно" ;;
            *) saw_sub=1; sub="$tok"; sub_idx=$i ;;
          esac
        fi
        if [ $saw_push -eq 1 ]; then
          case "$tok" in
            --tags|--follow-tags) deny "push тегов ($tok) запрещён" ;;
            --all|--mirror)       deny "массовый push ($tok) запрещён" ;;
            --delete|-d)          ;;          # удаление: цель всё равно проверяется по ref ниже
            -o|--push-option|--receive-pack|--exec) i=$((i+1)) ;;
            --repo) repo_opt=1; i=$((i+1)) ;;
            --repo=*) repo_opt=1 ;;
            *'$'*) deny "push с переменной в аргументе ($tok) не проверяется — укажи ref явно" ;;
            -*) ;;                            # прочие флаги (в т.ч. --force*) игнорируем — решает ref
            *)  refs+=("$tok") ;;             # remote и refspec'ы
          esac
        fi ;;
    esac
    i=$((i+1))
  done

  if [ $saw_git -eq 1 ]; then
    git_target=$saw_push
    for tok in "${tokens[@]}"; do case "$tok" in pull|merge) git_target=1 ;; esac; done
    if [ $git_target -eq 1 ]; then
      for tok in "${tokens[@]}"; do
        case "$tok" in
          --git-dir*|--work-tree*|GIT_DIR=*|GIT_WORK_TREE=*) deny "$tok с pull, merge или push не проверяется — use -C <dir>" ;;
        esac
      done
    fi
  fi

  if [ $saw_push -eq 0 ] && [ $branch_changed -eq 1 ] && { [ "$sub" = "merge" ] || [ "$sub" = "pull" ]; }; then
    deny "git $sub после смены ветки в той же команде. Branch changes inside one command: run checkout and push as separate commands."
  fi

  if [ $saw_push -eq 0 ] && { [ "$sub" = "merge" ] || [ "$sub" = "pull" ]; }; then
    for tok in "${tokens[@]:0:$sub_idx}"; do case "$tok" in --config-env*) git_cfg="$tok" ;; esac; done
    merge_abort=0
    for tok in "${tokens[@]}"; do [ "$tok" = "--abort" ] && merge_abort=1; done
    if [ "$sub" = "pull" ] || [ $merge_abort -eq 0 ]; then
      case "$repo_dir" in *'$'*) deny "git $sub в репозитории с переменной в пути ($repo_dir) не проверяется — укажи путь явно" ;; esac
      current_branch="$(branch_in "$repo_dir")"
      if [ -n "$current_branch" ] && is_protected "$current_branch" && [ -n "$git_cfg" ]; then
        deny "git -c $git_cfg перед $sub на защищённой ветке '$current_branch' ($repo_dir) не проверяется — разрешены только -c pull.rebase=... и -c pull.ff=..."
      fi
      if [ -n "$current_branch" ] && is_protected "$current_branch" \
        && ! ff_only_ok "$sub" "$current_branch" "${tokens[@]:$((sub_idx+1))}"; then
        deny "git $sub на защищённой ветке '$current_branch' ($repo_dir) разрешён только как fast-forward от своей upstream-ветки. Чтобы обновить локальную защищённую ветку, используй \`git pull --ff-only\`."
      fi
    fi
  fi

  if [ $saw_git -eq 1 ] && [ $saw_push -eq 0 ]; then
    case "$sub" in
      checkout|switch) branch_changed=1 ;;
      worktree) [ "${tokens[$((sub_idx+1))]:-}" = "add" ] && branch_changed=1 ;;
      branch)
        for tok in "${tokens[@]:$((sub_idx+1))}"; do
          case "$tok" in -f|--force|-M|-m|--move) branch_changed=1 ;; esac
        done ;;
    esac
  fi

  [ $saw_push -eq 1 ] || continue

  case "$repo_dir" in *'$'*) deny "push в репозитории с переменной в пути ($repo_dir) не проверяется — укажи путь явно" ;; esac
  current_branch="$(branch_in "$repo_dir")"

  if [ $repo_opt -eq 1 ]; then refs=("--repo" ${refs[@]+"${refs[@]}"}); fi

  if [ ${#refs[@]} -le 1 ]; then
    [ $branch_changed -eq 0 ] || deny "bare push после смены ветки в той же команде. Branch changes inside one command: run checkout and push as separate commands."
    # bare `git push` / `git push <remote>` — целевой ref = текущая ветка репозитория команды
    if [ -n "$current_branch" ] && is_protected "$current_branch"; then
      deny "bare push с защищённой ветки '$current_branch' ($repo_dir)"
    fi
    continue
  fi

  for ref in "${refs[@]:1}"; do
    if [ "$ref" = "HEAD" ] || [ "$ref" = "@" ]; then
      [ $branch_changed -eq 0 ] || deny "push $ref после смены ветки в той же команде. Branch changes inside one command: run checkout and push as separate commands."
      [ -n "$current_branch" ] && is_protected "$current_branch" \
        && deny "push HEAD с защищённой ветки '$current_branch' ($repo_dir)"
      continue
    fi
    case "$ref" in refs/tags/*|*:refs/tags/*) deny "push тега '$ref' запрещён" ;; esac
    is_protected "$ref" && deny "push защищённой ветки '$ref'"
    src="${ref%%:*}"; dst="${ref##*:}"
    { is_tag "$src" "$repo_dir" || is_tag "$dst" "$repo_dir"; } && deny "push тега '$ref' запрещён"
  done
done <<<"$normalized"

exit 0
