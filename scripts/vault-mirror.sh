#!/usr/bin/env bash
set -u

usage() {
  echo "usage: scripts/vault-mirror.sh [--dry-run] [<target dir>]" >&2
  exit 2
}

dry=0
target=""
while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run) dry=1 ;;
    -h|--help) usage ;;
    -*) usage ;;
    *) [ -z "$target" ] || usage; target="$1" ;;
  esac
  shift
done

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root" || exit 2
migration=".claude/skills/template-sync/migrations/2026-12-09-skills.md"

if [ -L specs ] || [ ! -d specs ]; then
  echo "vault-mirror: specs is a symlink or not a directory; follow part A of $migration" >&2
  exit 2
fi

if [ -z "$target" ]; then
  loc="$(sed -n 's/^per_task_spec_location:[[:space:]]*//p' specs/core/workspace.spec.md | head -n 1)"
  loc="${loc%"${loc##*[![:space:]]}"}"
  case "$loc" in
    ""|"<"*) echo "vault-mirror: vault is not configured"; exit 0 ;;
  esac
  case "$loc" in
    "~") loc="$HOME" ;;
    "~/"*) loc="$HOME/${loc#\~/}" ;;
  esac
  loc="${loc%/}"
  target="$(dirname "$loc")/Specs"
fi

case "$target" in
  "~") target="$HOME" ;;
  "~/"*) target="$HOME/${target#\~/}" ;;
esac
target="${target%/}"

case "$target" in
  */Specs) ;;
  *) echo "vault-mirror: target must end with /Specs: $target" >&2; exit 2 ;;
esac

parent="$(dirname "$target")"
if [ -d "$parent" ]; then
  abs="$(cd "$parent" && pwd -P)/Specs"
else
  case "$target" in
    /*) abs="$target" ;;
    *) abs="$root/$target" ;;
  esac
fi
root_real="$(pwd -P)"
case "$abs/" in
  "$root_real/"*|"$root/"*) echo "vault-mirror: target is inside the workspace: $abs" >&2; exit 2 ;;
esac

if [ -d "$target" ] && [ -n "$(ls -A "$target" 2>/dev/null)" ] && [ ! -f "$target/_MIRROR.md" ]; then
  echo "vault-mirror: $target is not empty and has no _MIRROR.md; refusing to overwrite" >&2
  exit 2
fi

opts=(-a --delete --exclude .DS_Store --exclude _MIRROR.md)
if [ "$dry" -eq 1 ]; then
  rsync -n -v "${opts[@]}" specs/ "$target/"
  echo "vault-mirror: dry run, nothing written -> $target"
  exit 0
fi

mkdir -p "$target" || exit 2
rsync "${opts[@]}" specs/ "$target/" || exit 2
{
  echo "Read-only copy of specs/. Do not edit: scripts/vault-mirror.sh overwrites this folder."
  echo "Source repository: $root"
  echo "Date: $(date +%Y-%m-%d)"
} > "$target/_MIRROR.md"
echo "vault-mirror: OK -> $target"
