#!/usr/bin/env python3
"""check-prose.py: fails if prose crosses the anti-slop thresholds.

Usage:
  check-prose.py file1.md file2.mdx ...
  check-prose.py --all           # scan **/*.md, **/*.mdx (skips vendored and build dirs)
  check-prose.py --copy FILES    # site copy mode: zero em dashes allowed
  check-prose.py --fix-dry-run   # list what would fail (never writes)

Thresholds: banned-word hits = 0; em dash <= 8 per 1000 words in docs, 0 in copy.
"""
import argparse, glob, re, sys
from pathlib import Path

HERE = Path(__file__).parent
BANNED = [w.strip().lower() for w in (HERE / "banned-words.txt").read_text().splitlines()
          if w.strip() and not w.startswith("#")]
PATTERNS = []
for line in (HERE / "banned-patterns.txt").read_text().splitlines():
    if "|||" not in line or line.startswith("#"):
        continue
    label, rx = [s.strip() for s in line.split("|||", 1)]
    PATTERNS.append((label, re.compile(rx, re.I | re.M)))

EM_DASH_MAX_PER_1000 = 8      # docs (slopCheck.md)
EM_DASH_MAX_COPY = 0          # site body copy (masterCheckList.md Copy #1)
BANNED_HIT_MAX = 0
SKIP_DIRS = {"node_modules", ".git", "dist", "build", ".next", "coverage", "vendor"}

def strip_code(text: str) -> str:
    """Remove fenced code blocks + inline code before checking prose."""
    text = re.sub(r"```[\s\S]*?```", "", text)
    text = re.sub(r"`[^`\n]+`", "", text)
    return text

def check_file(path: Path, copy_mode: bool = False) -> list[str]:
    raw = path.read_text(encoding="utf-8", errors="ignore")
    prose = strip_code(raw)
    words = prose.split()
    word_count = max(len(words), 1)
    problems = []

    # banned words
    lower = prose.lower()
    hits: dict[str, int] = {}
    for w in BANNED:
        n = len(re.findall(rf"\b{re.escape(w)}\b", lower))
        if n:
            hits[w] = n
    total_banned = sum(hits.values())
    if total_banned > BANNED_HIT_MAX:
        top = ", ".join(f"{w}×{n}" for w, n in
                        sorted(hits.items(), key=lambda kv: -kv[1])[:8])
        problems.append(f"banned words: {total_banned} hits ({top})")

    # em-dash density
    em = prose.count("—")
    if copy_mode:
        if em > EM_DASH_MAX_COPY:
            problems.append(f"em dashes in copy: {em} (max {EM_DASH_MAX_COPY})")
    else:
        per_1000 = (em / word_count) * 1000
        if per_1000 > EM_DASH_MAX_PER_1000:
            problems.append(f"em-dash density: {em} in {word_count} words "
                            f"({per_1000:.1f}/1000, max {EM_DASH_MAX_PER_1000})")

    # regex patterns
    for label, rx in PATTERNS:
        m = rx.search(prose)
        if m:
            snippet = m.group(0)[:60].replace("\n", " ")
            problems.append(f"pattern [{label}]: {snippet!r}")

    return problems

def collect_all() -> list[str]:
    files = glob.glob("**/*.md", recursive=True) + glob.glob("**/*.mdx", recursive=True)
    return sorted(f for f in files if not SKIP_DIRS.intersection(Path(f).parts))

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("files", nargs="*")
    ap.add_argument("--all", action="store_true")
    ap.add_argument("--copy", action="store_true")
    ap.add_argument("--fix-dry-run", action="store_true")
    args = ap.parse_args()

    files = collect_all() if args.all else args.files
    if not files:
        if args.all:
            print("PASS (no markdown files found)"); sys.exit(0)
        print("no files to check", file=sys.stderr); sys.exit(2)

    failed = 0
    for f in files:
        p = Path(f)
        if not p.exists() or p.is_dir():
            continue
        problems = check_file(p, copy_mode=args.copy)
        if problems:
            failed += 1
            print(f"\n✗ {f}")
            for prob in problems:
                print(f"    • {prob}")

    print(f"\n{'PASS' if failed == 0 else f'FAIL: {failed} file(s)'}")
    sys.exit(0 if failed == 0 else 1)

if __name__ == "__main__":
    main()
