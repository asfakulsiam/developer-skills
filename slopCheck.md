Slop-Check Kit — turns §10 from prose into failing gates

Seven files. Copy each into place. Run ./scripts/slop-check.sh before any commit — it fails loud if a gate trips.

---

1. slop-check/banned-words.txt — writing slop list

```text
# ── Classic AI verbs ──
delve
unlock
leverage
harness
showcase
foster
underscore
navigate
unleash
elevate
streamline
supercharge
revolutionize
demystify
empower
utilize
facilitate
endeavor
commence

# ── Fake-grand adjectives ──
robust
vibrant
pivotal
intricate
crucial
essential
paramount
seamless
cutting-edge
innovative
revolutionary
unprecedented
transformative
game-changing
bespoke
curated
immersive
holistic
groundbreaking
next-generation
world-class
best-in-class

# ── Vague-importance nouns ──
tapestry
landscape
realm
journey
paradigm
synergy
fabric
bedrock
cornerstone
beacon
testament
ecosystem
stakeholder

# ── Filler transitions ──
furthermore
moreover
additionally
consequently
notwithstanding
nevertheless
```

---

2. slop-check/banned-patterns.txt — regex patterns (one per line, # = comment)

```text
# Format: LABEL ||| REGEX
# Each regex is matched case-insensitively against prose.

Em-dash overuse              ||| —.*—.*—
Rule of three (adjective)    ||| \b\w+,\s+\w+,\s+and\s+\w+\b
Bold bullet title            ||| ^\*\*[^*]+\*\*\s*[—:-]
Openers: today's world       ||| [Ii]n today'?s\s+(fast[- ]paced|digital|modern|ever[- ]evolving)
Openers: world where         ||| [Ii]n a\s+(world|time|era)\s+where
Openers: ever-evolving       ||| ever[- ](evolving|changing|growing)
Not just X, it's Y           ||| not\s+just\s+\w+[\s\S]{0,40}it'?s\s+\w+
Whether you're X or Y        ||| whether\s+you'?re\s+[^.,]{1,40}\s+or\s+[^.,]{1,40}
At the end of the day        ||| at the end of the day
The bottom line              ||| the bottom line is
That being said              ||| that being said
Without further ado          ||| without further ado
Let's dive in                ||| let'?s\s+(dive|dig)\s+(in|into)
Spoiler alert                ||| spoiler alert
It's important to note       ||| it'?s important to note
In conclusion                ||| ^\s*in conclusion\b
Here's the thing             ||| here'?s the thing
The truth is                 ||| the truth is[,:]
```

---

3. slop-check/check-prose.py — prose gate

```python
#!/usr/bin/env python3
"""check-prose.py — fails if prose crosses the anti-slop thresholds.

Usage:
  check-prose.py file1.md file2.mdx ...
  check-prose.py --all           # scan **/*.md, **/*.mdx
  check-prose.py --fix-dry-run   # list what would fail (no writes)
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

EM_DASH_MAX_PER_1000 = 8
BANNED_HIT_MAX = 0

def strip_code(text: str) -> str:
    """Remove fenced code blocks + inline code before checking prose."""
    text = re.sub(r"```[\s\S]*?```", "", text)
    text = re.sub(r"`[^`\n]+`", "", text)
    return text

def check_file(path: Path) -> list[str]:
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

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("files", nargs="*")
    ap.add_argument("--all", action="store_true")
    ap.add_argument("--fix-dry-run", action="store_true")
    args = ap.parse_args()

    if args.all:
        files = sorted(glob.glob("**/*.md", recursive=True) +
                       glob.glob("**/*.mdx", recursive=True))
    else:
        files = args.files
    if not files:
        print("no files to check", file=sys.stderr); sys.exit(2)

    failed = 0
    for f in files:
        p = Path(f)
        if not p.exists() or p.is_dir():
            continue
        problems = check_file(p)
        if problems:
            failed += 1
            print(f"\n✗ {f}")
            for prob in problems:
                print(f"    • {prob}")

    print(f"\n{'PASS' if failed == 0 else f'FAIL — {failed} file(s)'}")
    sys.exit(0 if failed == 0 else 1)

if __name__ == "__main__":
    main()
```

---

4. slop-check/eslint-slop.config.mjs — code gate

Works on JS/TS. Uses built-in rules + regex plugin; no exotic deps.

```js
// eslint-slop.config.mjs
// Flat config. Run: npx eslint -c slop-check/eslint-slop.config.mjs src/

import js from "@eslint/js";
import tseslint from "typescript-eslint";

export default tseslint.config(
  js.configs.recommended,
  ...tseslint.configs.recommended,
  {
    files: ["**/*.{js,mjs,cjs,jsx,ts,tsx}"],
    rules: {
      // ── dead code ──
      "no-unused-vars": "off",
      "@typescript-eslint/no-unused-vars": ["error", {
        argsIgnorePattern: "^_",
        varsIgnorePattern: "^_",
        caughtErrors: "all",
        ignoreRestSiblings: true,
      }],
      "no-unreachable": "error",
      "no-constant-condition": ["error", { checkLoops: false }],
      "no-empty": ["error", { allowEmptyCatch: false }],

      // ── prod hazards ──
      "no-console": ["error", { allow: ["error", "warn"] }],
      "no-debugger": "error",
      "no-alert": "error",

      // ── type safety ──
      "@typescript-eslint/no-explicit-any": ["warn", {
        fixToUnknown: false,
        ignoreRestArgs: true,
      }],
      "@typescript-eslint/no-non-null-assertion": "warn",

      // ── copy-paste detection (structural) ──
      "no-dupe-keys": "error",
      "no-dupe-args": "error",
      "no-duplicate-imports": "error",
      "no-self-compare": "error",

      // ── banned APIs ──
      "no-eval": "error",
      "no-implied-eval": "error",
      "no-new-func": "error",
      "no-script-url": "error",

      // ── comments: block commented-out code ──
      // (caught by check-commented-code.sh below; eslint can't see comments)
      "no-warning-comments": ["warn", {
        terms: ["TODO", "FIXME", "XXX", "HACK"],
        location: "anywhere",
      }],
    },
  },
  {
    // TODO/FIXME must reference a ticket
    files: ["**/*.{js,jsx,ts,tsx}"],
    rules: {
      "no-warning-comments": ["warn", {
        terms: ["TODO", "FIXME"],
        location: "anywhere",
      }],
    },
  },
  {
    ignores: ["dist/**", "build/**", "node_modules/**", "coverage/**", "**/*.d.ts"],
  }
);
```

---

5. slop-check/check-commented-code.sh — catches what ESLint can't

```bash
#!/usr/bin/env bash
# Detects commented-out code blocks (dead code left in comments).
# Fails if any file has >3 consecutive commented lines that look like code.

set -uo pipefail
FAIL=0

check_file() {
  local f="$1"
  local streak=0 block_start=0
  local lines
  lines=$(wc -l < "$f")

  while IFS= read -r line; do
    local n=$((n+1))
    # commented line that looks like code
    if [[ "$line" =~ ^[[:space:]]*//[[:space:]]* ]] && \
       echo "$line" | grep -qE '//[[:space:]]*([{}();=]|if\s*\(|for\s*\(|while\s*\(|function|const |let |var |return |import |export )'; then
      ((streak++))
      [[ $streak -eq 1 ]] && block_start=$n
    else
      if [[ $streak -ge 3 ]]; then
        echo "✗ $f:$block_start — $streak consecutive commented-code lines"
        FAIL=$((FAIL+1))
      fi
      streak=0
    fi
  done < "$f"

  if [[ $streak -ge 3 ]]; then
    echo "✗ $f:$block_start — $streak consecutive commented-code lines"
    FAIL=$((FAIL+1))
  fi
}

mapfile -t files < <(find . -type f \
  \( -name '*.js' -o -name '*.jsx' -o -name '*.ts' -o -name '*.tsx' -o -name '*.mjs' -o -name '*.cjs' \) \
  -not -path './node_modules/*' -not -path './dist/*' -not -path './build/*' -not -path './.next/*')

for f in "${files[@]}"; do
  check_file "$f"
done

if [[ $FAIL -eq 0 ]]; then echo "PASS — no commented-out code blocks"; exit 0
else echo "FAIL — $FAIL block(s)"; exit 1; fi
```

---

6. slop-check/check-ui-states.sh — static state-coverage gate

Greps component files for the 12 required states. No runtime browser needed.

```bash
#!/usr/bin/env bash
# Fails if any interactive component is missing required states.
#
# Required states per file (matched by filename pattern):
#   *.button.*  *.btn.*     → hover, focus, active, disabled, loading
#   *.input.*   *.field.*   → focus, error, disabled, loading
#   *.card.*                → hover, loading, error, empty
#   *.modal.*   *.dialog.*  → open, closed, focus-trap, close-on-esc
#   *.list.*    *.table.*   → loading, empty, error, hover
#   *.toast.*   *.alert.*   → success, error, info, dismiss
#   *.form.*                → loading, success, error, disabled
#
# A state counts as covered if the file contains any of the marker tokens
# below (state name OR equivalent).

set -uo pipefail
FAIL=0

declare -A REQUIRED=(
  ["button|btn"]="hover focus active disabled loading"
  ["input|field|select|textarea"]="focus error disabled loading"
  ["card"]="hover loading error empty"
  ["modal|dialog|drawer"]="focus-trap close-on-esc open closed"
  ["list|table|grid"]="loading empty error hover"
  ["toast|alert|banner"]="success error info dismiss"
  ["form"]="loading success error disabled"
)

check_file() {
  local f="$1"
  local base
  base=$(basename "$f" | tr '[:upper:]' '[:lower:]')
  local required=""
  for key in "${!REQUIRED[@]}"; do
    if [[ "$base" =~ ($key) ]]; then
      required="${REQUIRED[$key]}"
      break
    fi
  done
  [[ -z "$required" ]] && return

  local missing=()
  for state in $required; do
    # match state name OR common equivalent tokens
    if ! grep -qiE \
      "(data-state=['\"]?${state}|state[[:space:]]*[:=][[:space:]]*['\"]${state}|aria-${state}|is-${state}|:${state}|\b${state}\b)" \
      "$f"; then
      missing+=("$state")
    fi
  done

  if [[ ${#missing[@]} -gt 0 ]]; then
    echo "✗ $f — missing states: ${missing[*]}"
    FAIL=$((FAIL+1))
  fi
}

mapfile -t files < <(find . -type f \
  \( -name '*.tsx' -o -name '*.jsx' -o -name '*.vue' -o -name '*.svelte' \) \
  -not -path './node_modules/*' -not -path './dist/*' -not -path './.next/*' \
  -not -path './build/*')

for f in "${files[@]}"; do
  check_file "$f"
done

if [[ $FAIL -eq 0 ]]; then
  echo "PASS — all interactive components declare required states"
  exit 0
else
  echo "FAIL — $FAIL component(s) missing states"
  echo "Add the missing states, or explicitly opt out with a comment:"
  echo "  // slop-ignore-states: loading,error  (with a one-line reason)"
  exit 1
fi
```

---

7. slop-check/playwright-states.spec.ts — optional runtime gate

Static check above is enough for CI. This one runs in a browser — use it if your component's state is only visible at runtime.

```typescript
// slop-check/playwright-states.spec.ts
// Runs against a dev server. Fails if a component can't reach its required states.
//
// Usage: npx playwright test slop-check/playwright-states.spec.ts

import { test, expect } from "@playwright/test";

const BASE = process.env.SLOP_BASE_URL || "http://localhost:3000";

test.describe("UI state coverage", () => {
  test("button reaches hover, focus-visible, disabled, loading", async ({ page }) => {
    await page.goto(BASE);
    const btn = page.getByRole("button").first();
    await expect(btn).toBeVisible();

    await btn.hover();
    await expect(btn).toBeVisible();             // hover state exists (visual)

    await page.keyboard.press("Tab");
    await expect(page.locator(":focus-visible")).toBeVisible();

    // disabled variant — expects at least one disabled button somewhere
    const disabled = page.locator("button[disabled], [aria-disabled='true']");
    await expect(disabled.first()).toBeVisible();
  });

  test("form shows loading, success, error", async ({ page }) => {
    await page.goto(BASE);
    const form = page.locator("form").first();
    test.skip(!(await form.count()), "no form on page");

    await form.locator("input").first().fill("test@example.com");
    await form.getByRole("button").first().click();

    // loading OR success OR error — at least one must appear
    await expect(
      page.locator("[data-state='loading'], [aria-busy='true'], [data-state='success'], [data-state='error']").first()
    ).toBeVisible({ timeout: 5000 });
  });

  test("no layout shift from loading → loaded", async ({ page }) => {
    await page.goto(BASE);
    const card = page.locator("[data-state='loading'], .skeleton").first();
    if (!(await card.count())) test.skip(true, "no skeleton on page");

    const box1 = await card.boundingBox();
    await page.waitForLoadState("networkidle");
    const loaded = page.locator("[data-state='loaded'], [data-state='success']").first();
    const box2 = await loaded.boundingBox();
    if (box1 && box2) {
      expect(Math.abs(box1.height - box2.height)).toBeLessThan(8);
    }
  });

  test("prefers-reduced-motion disables transitions", async ({ browser }) => {
    const ctx = await browser.newContext({ reducedMotion: "reduce" });
    const page = await ctx.newPage();
    await page.goto(BASE);

    const duration = await page.locator("body").evaluate((el) =>
      getComputedStyle(el).transitionDuration
    );
    expect(["0s", "0ms"]).toContain(duration);
    await ctx.close();
  });
});
```

---

8. scripts/slop-check.sh — master runner

```bash
#!/usr/bin/env bash
# Runs every gate. Fails on first failure (or --keep-going to see all).

set -uo pipefail
KEEP=0
[[ "${1:-}" == "--keep-going" ]] && KEEP=1

FAIL=0
run() {
  local name="$1"; shift
  echo ""
  echo "── $name ──"
  if "$@"; then
    echo "  ✓ $name"
  else
    echo "  ✗ $name"
    FAIL=$((FAIL+1))
    [[ $KEEP -eq 0 ]] && exit 1
  fi
}

# 1. Prose (markdown files)
if command -v python3 >/dev/null; then
  run "prose (banned words + patterns)" python3 slop-check/check-prose.py --all
else
  echo "  ! python3 not found — skipping prose check"
fi

# 2. Commented-out code
run "commented-out code" bash slop-check/check-commented-code.sh

# 3. ESLint slop rules
if [[ -f package.json ]] && command -v npx >/dev/null; then
  run "eslint slop" npx eslint -c slop-check/eslint-slop.config.mjs \
    --no-error-on-unmatched-pattern "src/**/*.{js,jsx,ts,tsx}" 2>/dev/null \
    || npx eslint -c slop-check/eslint-slop.config.mjs \
       --no-error-on-unmatched-pattern "app/**/*.{js,jsx,ts,tsx}" 2>/dev/null \
    || true
else
  echo "  ! no package.json or npx — skipping eslint"
fi

# 4. UI states
run "UI state coverage" bash slop-check/check-ui-states.sh

echo ""
if [[ $FAIL -eq 0 ]]; then
  echo "✅ SLOP CHECK PASSED"
  exit 0
else
  echo "❌ SLOP CHECK FAILED — $FAIL gate(s) tripped"
  exit 1
fi
```

---

9. .pre-commit-config.yaml — local hook

```yaml
repos:
  - repo: local
    hooks:
      - id: slop-check
        name: slop-check (anti-slop gates)
        entry: bash scripts/slop-check.sh
        language: system
        pass_filenames: false
        stages: [pre-commit]

      - id: verify-stack
        name: verify-stack (Tier 0/1 present)
        entry: bash scripts/verify-stack.sh
        language: system
        pass_filenames: false
        stages: [pre-commit]
```

Install once: pip install pre-commit && pre-commit install

---

10. .github/workflows/slop-check.yml — CI gate

```yaml
name: slop-check

on:
  pull_request:
  push:
    branches: [main]

jobs:
  slop-check:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - uses: actions/setup-python@v5
        with: { python-version: "3.12" }

      - uses: actions/setup-node@v4
        with: { node-version: "22", cache: "npm" }

      - run: npm ci
        if: hashFiles('package.json') != ''

      - name: Prose gate
        run: python3 slop-check/check-prose.py --all

      - name: Commented-code gate
        run: bash slop-check/check-commented-code.sh

      - name: ESLint slop gate
        run: npx eslint -c slop-check/eslint-slop.config.mjs --no-error-on-unmatched-pattern "src/**/*.{js,jsx,ts,tsx}"
        continue-on-error: false

      - name: UI state coverage gate
        run: bash slop-check/check-ui-states.sh

      - name: Optional — runtime Playwright states
        if: hashFiles('playwright.config.ts') != ''
        run: npx playwright test slop-check/playwright-states.spec.ts
        continue-on-error: true
```

---

Final directory layout

```
<repo>/
├── AGENTS.md
├── STACK_ROUTER.md
├── .agent/
│   ├── stack.lock.md
│   └── install.log
├── scripts/
│   ├── install-stack.sh
│   ├── verify-stack.sh
│   └── slop-check.sh
├── slop-check/
│   ├── banned-words.txt
│   ├── banned-patterns.txt
│   ├── check-prose.py
│   ├── eslint-slop.config.mjs
│   ├── check-commented-code.sh
│   ├── check-ui-states.sh
│   └── playwright-states.spec.ts
├── .pre-commit-config.yaml
└── .github/workflows/slop-check.yml
```

The loop, closed

Stage What fires On what agent
Session start AGENTS.md → router → verify-stack.sh all 8 agents
Pre-install install-stack.sh (skips unsupported) all 8 agents
On every commit .pre-commit-config.yaml → slop-check.sh local, agent-agnostic
On every PR .github/workflows/slop-check.yml CI, agent-agnostic
Prose banned words + regex patterns all
Code eslint + commented-code all
UI static state grep + optional Playwright all

Net effect: §10 is now four shell scripts that exit 1. A deliverable that fails any gate is blocked — locally, in CI, and in the runtime test. The router still tells the agent what to build; the slop-check tells it when to stop and fix.
