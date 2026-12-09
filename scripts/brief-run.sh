#!/usr/bin/env bash
set -uo pipefail

usage() {
  cat <<'USAGE'
usage: scripts/brief-run.sh [--dry-run] <vendor> <model> <effort> <dir> <brief-file> <task-id> <done-log> [--read-only] [-- <extra CLI args>]
       scripts/brief-run.sh --help

Runs one brief through `codex exec` or `claude -p` by the cross-call template in
~/git/agent-memory/rules/agent-common-rules.md, section 7. Start it in the background and
wait for the done-log line.

  vendor      codex | claude
  model       codex: the model name (for example gpt-6.1-terra); claude: haiku|sonnet|opus|fable
  effort      low | medium | high
  dir         the workspace or the assigned worktree
  brief-file  the brief (template: common rules, section 8)
  task-id     the id in the done-log line and in the output file names
  done-log    the file that gets the line: DONE <task-id> exit=<code> <HH:MM>
  --read-only analysis and review (codex: -s read-only; claude: --permission-mode plan)
              without it: codex -s workspace-write; claude --permission-mode acceptEdits
  --dry-run   print the command, do not run it
  -- <args>   pass the rest to the CLI as it is, for example
              codex: --dangerously-bypass-approvals-and-sandbox (isolated worktree only)
              claude: --add-dir <dir2> --allowedTools "Bash(<cmd>:*)"

Relative paths of dir, brief-file and done-log are resolved from the current directory.

Checks before the launch: the brief file is not empty and has the lines "## Goal" and "## Report".
Output: <dir>/<vendor>-<task-id>-last.md (last message) and <dir>/<vendor>-<task-id>.log.
If the log (or, after a non-zero exit, the last message) has a usage-limit or rate-limit message, the script prints "LIMIT <vendor>".
Give the same brief to the other vendor at the same model level.

Policy: the script calls only the unmodified `codex` and `claude` CLIs with the login of the user.
It does not read, copy or pass credentials. It does not call the Anthropic API directly.
USAGE
}

dry=0; ro=0; args=(); extra=()
while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --dry-run) dry=1 ;;
    --read-only) ro=1 ;;
    --) shift; extra=("$@"); break ;;
    *) args+=("$1") ;;
  esac
  shift
done
[ ${#args[@]} -eq 7 ] || { usage >&2; exit 2; }
vendor="${args[0]}"; model="${args[1]}"; effort="${args[2]}"; dir="${args[3]}"
brief="${args[4]}"; task="${args[5]}"; done_log="${args[6]}"

case "$vendor" in codex|claude) ;; *) echo "vendor must be codex or claude" >&2; exit 2 ;; esac
case "$effort" in low|medium|high) ;; *) echo "effort must be low, medium or high" >&2; exit 2 ;; esac
[ -d "$dir" ] || { echo "no directory $dir" >&2; exit 2; }
abs() { case "$1" in /*) printf '%s' "$1" ;; *) printf '%s/%s' "$PWD" "$1" ;; esac; }
dir="$(cd "$dir" && pwd)"; brief="$(abs "$brief")"; done_log="$(abs "$done_log")"

last="$dir/$vendor-$task-last.md"
log="$dir/$vendor-$task.log"

fail_brief() {
  echo "$1" >&2
  if [ "$dry" -eq 0 ]; then echo "DONE $task exit=2 $(date +%H:%M)" >> "$done_log"; fi
  exit 2
}
[ -s "$brief" ] || fail_brief "brief file is missing or empty: $brief"
grep -q '^## Goal' "$brief" || fail_brief "brief has no '## Goal' line: $brief"
grep -q '^## Report' "$brief" || fail_brief "brief has no '## Report' line: $brief"
command -v "$vendor" >/dev/null || fail_brief "$vendor CLI not installed"

if [ "$vendor" = "codex" ]; then
  cmd=(codex exec -C "$dir" -m "$model" -c "model_reasoning_effort=$effort")
  if [ "$ro" -eq 1 ]; then cmd+=(-s read-only); else cmd+=(-s workspace-write); fi
  git -C "$dir" rev-parse --git-dir >/dev/null 2>&1 || cmd+=(--skip-git-repo-check)
  cmd+=(--ephemeral -o "$last")
  [ ${#extra[@]} -eq 0 ] || cmd+=("${extra[@]}")
  cmd+=(-)
else
  cmd=(claude -p --model "$model" --effort "$effort")
  if [ "$ro" -eq 1 ]; then cmd+=(--permission-mode plan); else cmd+=(--permission-mode acceptEdits); fi
  [ ${#extra[@]} -eq 0 ] || cmd+=("${extra[@]}")
fi

if [ "$dry" -eq 1 ]; then
  if [ "$vendor" = "codex" ]; then
    echo "cd $dir && ${cmd[*]} < $brief > $log 2>&1"
  else
    echo "cd $dir && ${cmd[*]} < $brief > $last 2> $log"
  fi
  echo "echo \"DONE $task exit=\$? \$(date +%H:%M)\" >> $done_log"
  exit 0
fi

cd "$dir" || exit 2
if [ "$vendor" = "codex" ]; then
  "${cmd[@]}" < "$brief" > "$log" 2>&1
else
  "${cmd[@]}" < "$brief" > "$last" 2> "$log"
fi
code=$?

limit_re='usage limit|rate limit|rate_limit|limit reached|too many requests'
limit_files=("$log")
[ "$code" -eq 0 ] || limit_files+=("$last")
if cat "${limit_files[@]}" 2>/dev/null | grep -qiE "$limit_re"; then
  echo "LIMIT $vendor"
fi
echo "DONE $task exit=$code $(date +%H:%M)" >> "$done_log"
exit "$code"
