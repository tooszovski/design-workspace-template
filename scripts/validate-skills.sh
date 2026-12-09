#!/usr/bin/env bash
set -u

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root" || exit 2

python3 - "$root" <<'PY'
import glob
import os
import re
import sys

root = sys.argv[1]
os.chdir(root)
fails = []
warns = []


def fail(msg):
    fails.append(msg)
    print("FAIL: " + msg)


def warn(msg):
    warns.append(msg)
    print("WARN: " + msg)


exempt = set()
if os.path.exists("scripts/validate-skills.exempt"):
    for line in open("scripts/validate-skills.exempt", encoding="utf-8"):
        line = line.split("#", 1)[0].strip()
        if line:
            exempt.add(line)


def skill_dir(path):
    parts = path.split("/")
    return parts[2] if len(parts) > 2 and parts[:2] == [".claude", "skills"] else None


def is_exempt(path):
    return skill_dir(path) in exempt


def front_matter(path):
    text = open(path, encoding="utf-8").read()
    m = re.match(r"---[ \t]*\n(.*?)\n---[ \t]*(?:\n|$)", text, re.S)
    if not m:
        return None, text
    fields = {}
    for line in m.group(1).splitlines():
        km = re.match(r"([A-Za-z_][A-Za-z0-9_-]*):[ \t]*(.*)$", line)
        if not km:
            continue
        value = km.group(2).strip()
        if len(value) >= 2 and value[0] == value[-1] and value[0] in "\"'":
            value = value[1:-1]
        fields[km.group(1)] = value
    return fields, text


def fm_lines(text):
    m = re.match(r"---[ \t]*\n(.*?)\n---[ \t]*(?:\n|$)", text, re.S)
    return m.group(1).splitlines() if m else []


skills = sorted(p for p in glob.glob(".claude/skills/*/SKILL.md") if not is_exempt(p))
agents = sorted(p for p in glob.glob(".claude/agents/*.md") if os.path.basename(p) != "README.md")

desc_total = 0
for path in skills:
    name = os.path.basename(os.path.dirname(path))
    fields, _ = front_matter(path)
    if fields is None:
        fail(f"{path}: no front matter")
        continue
    if fields.get("name") != name:
        fail(f"{path}: name '{fields.get('name', '')}' is not the directory name '{name}'")
    desc = fields.get("description", "")
    if not desc:
        fail(f"{path}: empty description")
        continue
    size = len(desc.encode("utf-8"))
    desc_total += size
    if size > 400:
        fail(f"{path}: description is {size} bytes (limit 400)")
if desc_total > 9000:
    fail(f"descriptions total {desc_total} bytes (limit 9000)")

claude_bytes = os.path.getsize("CLAUDE.md") if os.path.exists("CLAUDE.md") else 0
if claude_bytes > 12000:
    fail(f"CLAUDE.md is {claude_bytes} bytes (limit 12000)")

domain_specs = {os.path.basename(p)[: -len(".spec.md")] for p in glob.glob("specs/domain/*.spec.md")}
domain_skills = {os.path.basename(os.path.dirname(p))[len("domain-"):] for p in glob.glob(".claude/skills/domain-*/SKILL.md")}
for n in sorted(domain_specs):
    skill = f".claude/skills/domain-{n}/SKILL.md"
    if n not in domain_skills:
        fail(f"specs/domain/{n}.spec.md has no skill domain-{n}")
    elif f"specs/domain/{n}.spec.md" not in open(skill, encoding="utf-8").read():
        fail(f"{skill}: does not name specs/domain/{n}.spec.md")
for n in sorted(domain_skills - domain_specs):
    fail(f".claude/skills/domain-{n}: no specs/domain/{n}.spec.md")

path_re = re.compile(r"(?<![A-Za-z0-9._/-])((?:specs|scripts|\.claude)/[A-Za-z0-9._/-]+\.(?:md|sh|prompt))(?![A-Za-z0-9_])")
md_files = sorted(set(glob.glob(".claude/skills/**/*.md", recursive=True)) | set(glob.glob(".claude/agents/*.md")))
for path in md_files:
    if "/migrations/" in path or is_exempt(path):
        continue
    for i, line in enumerate(open(path, encoding="utf-8").read().splitlines(), 1):
        for ref in path_re.findall(line):
            if os.path.exists(ref):
                continue
            if ref.startswith("specs/domain/") and not os.path.basename(os.path.dirname(path)).startswith("domain-"):
                warn(f"{path}:{i}: domain spec absent in this workspace: {ref}")
            else:
                fail(f"{path}:{i}: path does not exist: {ref}")

cyr = re.compile(r"[Ѐ-ӿ]")
for path in skills + agents:
    text = open(path, encoding="utf-8").read()
    for i, line in enumerate(text.splitlines(), 1):
        if line.startswith("description:"):
            continue
        if cyr.search(line):
            fail(f"{path}:{i}: Cyrillic outside description")

ph = re.compile(r"<[A-Z][A-Z_]{2,}>")
for path in sorted(set(glob.glob(".claude/skills/**/*", recursive=True)) | set(glob.glob(".claude/agents/**/*", recursive=True))):
    if not os.path.isfile(path) or "/migrations/" in path or is_exempt(path) or os.path.basename(path) == "brief-template.md":
        continue
    for i, line in enumerate(open(path, encoding="utf-8", errors="replace").read().splitlines(), 1):
        for m in ph.findall(line):
            fail(f"{path}:{i}: placeholder {m}")

for path in agents:
    _, text = front_matter(path)
    if not any(re.match(r"model:[ \t]*\S", l) for l in fm_lines(text)):
        fail(f"{path}: no model: line in front matter")

if fails:
    print(f"validate-skills: {len(fails)} failure(s)")
    sys.exit(1)
extra = f", {len(exempt)} exempt" if exempt else ""
extra += f", {len(warns)} warnings" if warns else ""
print(f"validate-skills: OK ({len(skills)} skills, {len(agents)} agents, CLAUDE.md {claude_bytes} bytes, descriptions {desc_total} bytes{extra})")
PY
