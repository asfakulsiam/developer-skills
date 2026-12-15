#!/usr/bin/env bash
# Master runner. Runs every gate from the project root.
# Fails on first failure, or pass --keep-going to see all.
#
# Gate files: ./slop-check/ if the project has a copy, else this skill's folder.
# Fix vs source kit: the ESLint step ended in `|| true`, so it could never fail.

set -uo pipefail
KEEP=0
[[ "${1:-}" == "--keep-going" ]] && KEEP=1

SKILL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if [[ -d ./slop-check ]]; then SC=./slop-check; else SC="$SKILL_DIR/slop-check"; fi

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
    [[ $KEEP -eq 0 ]] && { echo "SLOP CHECK FAILED"; exit 1; }
  fi
}

# 1. Prose (markdown files)
if command -v python3 >/dev/null; then
  run "prose (banned words + patterns)" python3 "$SC/check-prose.py" --all
else
  echo "  ✗ python3 not found: prose gate cannot run"; FAIL=$((FAIL+1))
fi

# 2. Commented-out code
run "commented-out code" bash "$SC/check-commented-code.sh"

# 3. ESLint slop rules (JS/TS projects)
if [[ -f package.json ]]; then
  targets=()
  for d in src app lib components pages; do [[ -d "$d" ]] && targets+=("$d"); done
  if [[ ${#targets[@]} -eq 0 ]]; then
    echo "  ! no src/ app/ lib/ components/ pages/: eslint skipped"
  elif ! npx --no-install eslint --version >/dev/null 2>&1; then
    echo "  ✗ eslint not installed: npm i -D eslint @eslint/js typescript-eslint"; FAIL=$((FAIL+1))
    [[ $KEEP -eq 0 ]] && exit 1
  else
    run "eslint slop" npx --no-install eslint -c "$SC/eslint-slop.config.mjs" \
      --no-error-on-unmatched-pattern "${targets[@]}"
  fi
else
  echo "  ! no package.json: eslint skipped"
fi

# 4. UI states
run "UI state coverage" bash "$SC/check-ui-states.sh"

echo ""
if [[ $FAIL -eq 0 ]]; then
  echo "SLOP CHECK PASSED"
  exit 0
else
  echo "SLOP CHECK FAILED: $FAIL gate(s) tripped"
  exit 1
fi
