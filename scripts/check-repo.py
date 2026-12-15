#!/usr/bin/env python3
"""Repository rules. Exit 0 only when every rule holds. Stdlib only.

Usage: python3 scripts/check-repo.py
"""
import json, re, subprocess, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
NAME = "production-grade-dev"
SKILL = ROOT / "skills" / NAME
errors: list[str] = []


def fail(msg: str) -> None:
    errors.append(msg)


def frontmatter(path: Path) -> dict:
    text = path.read_text(encoding="utf-8")
    m = re.match(r"^---\n(.*?)\n---\n", text, re.S)
    if not m:
        fail(f"{path.name}: no front matter")
        return {}
    data, parent = {}, None
    for line in m.group(1).splitlines():
        if re.match(r"^\S[^:]*:", line):
            key, _, val = line.partition(":")
            parent = key.strip()
            data[parent] = val.strip()
        elif parent and line.startswith("  ") and ":" in line:
            key, _, val = line.strip().partition(":")
            data[f"{parent}.{key.strip()}"] = val.strip()
    return data


# 1. Layout
if (ROOT / "SKILL.md").exists():
    fail("root SKILL.md exists: it shadows skills/ for npx skills add")
for rel in ["SKILL.md", "VERSION", "README.md", "checklists", "reference", "scripts", "slop-check"]:
    if not (SKILL / rel).exists():
        fail(f"missing skills/{NAME}/{rel}")
for d in (ROOT / "skills").iterdir():
    if d.is_dir() and not (d / "SKILL.md").exists():
        fail(f"skills/{d.name}/ has no SKILL.md")

# 2. Front matter
fm = frontmatter(SKILL / "SKILL.md")
if fm.get("name") != NAME:
    fail(f"front matter name {fm.get('name')!r} != folder name {NAME!r}")
desc = fm.get("description", "")
if not desc.startswith("Use "):
    fail("description must start with 'Use ' (it tells the agent when to load the skill)")
if len(desc) > 1024:
    fail(f"description is {len(desc)} chars (limit 1024)")
if fm.get("license") != "MIT":
    fail("license must be MIT")

# 3. One version everywhere
version = (SKILL / "VERSION").read_text().strip()
versions = {"SKILL.md metadata.version": fm.get("metadata.version")}
for rel in [".claude-plugin/plugin.json", ".codex-plugin/plugin.json", ".cursor-plugin/plugin.json", "gemini-extension.json"]:
    versions[rel] = json.loads((ROOT / rel).read_text()).get("version")
mk = json.loads((ROOT / ".claude-plugin/marketplace.json").read_text())
versions["marketplace.json metadata"] = mk["metadata"]["version"]
versions["marketplace.json plugin"] = mk["plugins"][0]["version"]
m = re.search(r"Version: (\S+)", (ROOT / "llms.txt").read_text())
versions["llms.txt"] = m.group(1) if m else None
for where, v in versions.items():
    if v != version:
        fail(f"{where} is {v!r}, VERSION is {version!r}")
if f"## {version}" not in (ROOT / "CHANGELOG.md").read_text():
    fail(f"CHANGELOG.md has no '## {version}' entry")

# 4. Banned-word list in SKILL.md matches slop-check/banned-words.txt
words = [w.strip() for w in (SKILL / "slop-check/banned-words.txt").read_text().splitlines()
         if w.strip() and not w.startswith("#")]
skill_text = (SKILL / "SKILL.md").read_text(encoding="utf-8")
missing = [w for w in words if w not in skill_text]
if missing:
    fail(f"banned words missing from SKILL.md: {missing[:5]}")


# 5. Tools: dist current, prose gate, shell syntax, python compile
def run(cmd: list[str], label: str) -> None:
    r = subprocess.run(cmd, cwd=ROOT, capture_output=True, text=True)
    if r.returncode != 0:
        fail(f"{label}:\n{(r.stdout + r.stderr).strip()}")


run([sys.executable, "scripts/build-dist.py", "--check"], "dist")
run([sys.executable, str(SKILL / "slop-check/check-prose.py"), "--all"], "prose gate")
for sh in sorted(ROOT.rglob("*.sh")):
    run(["bash", "-n", str(sh)], f"bash -n {sh.relative_to(ROOT)}")
for py in sorted(ROOT.rglob("*.py")):
    run([sys.executable, "-c", f"import ast,sys; ast.parse(open({str(py)!r}).read())"], f"python syntax {py.relative_to(ROOT)}")

if errors:
    print("\n".join(f"✗ {e}" for e in errors))
    print(f"\n{len(errors)} rule(s) failed")
    sys.exit(1)
print(f"✓ repository rules pass ({NAME} {version})")
