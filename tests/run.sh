#!/usr/bin/env bash
# Gate self-test: each gate must pass clean input and fail slop. Bash + python3 only.
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SC="$ROOT/skills/production-grade-dev/slop-check"
RUNNER="$ROOT/skills/production-grade-dev/scripts/slop-check.sh"
FAIL=0

expect() {  # $1 pass|fail, $2 label, rest = command
  local want="$1" label="$2"; shift 2
  if "$@" >/dev/null 2>&1; then got=pass; else got=fail; fi
  if [[ "$got" == "$want" ]]; then echo "  ✓ $label"; else echo "  ✗ $label (wanted $want, got $got)"; FAIL=$((FAIL+1)); fi
}

T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT

printf '# Setup\n\nRun the installer, then open the dashboard.\n' > "$T/good.md"
printf '# Setup\n\nThis robust tool will elevate your seamless workflow.\n' > "$T/bad.md"
expect pass "prose: clean doc passes" python3 "$SC/check-prose.py" "$T/good.md"
expect fail "prose: banned words fail" python3 "$SC/check-prose.py" "$T/bad.md"

mkdir -p "$T/cc-good" "$T/cc-bad"
printf 'export const a = 1;\n// keeps the total in cents\n' > "$T/cc-good/a.ts"
printf 'export const a = 1;\n// const b = 2;\n// const c = 3;\n// return b + c;\n' > "$T/cc-bad/a.ts"
expect pass "commented code: clean file passes" bash -c "cd '$T/cc-good' && bash '$SC/check-commented-code.sh'"
expect fail "commented code: 3 dead lines fail" bash -c "cd '$T/cc-bad' && bash '$SC/check-commented-code.sh'"

mkdir -p "$T/ui/src"
printf 'export function Button() { return <button className="hover:x">Go</button>; }\n' > "$T/ui/src/button.tsx"
expect fail "UI states: button without states fails" bash -c "cd '$T/ui' && bash '$SC/check-ui-states.sh'"

mkdir -p "$T/empty"
expect pass "runner: empty project passes" bash -c "cd '$T/empty' && bash '$RUNNER'"
cp "$T/bad.md" "$T/empty/README.md"
expect fail "runner: slop README fails" bash -c "cd '$T/empty' && bash '$RUNNER'"

echo ""
[[ $FAIL -eq 0 ]] && { echo "✓ gate self-test passed"; exit 0; }
echo "✗ $FAIL gate test(s) failed"; exit 1
