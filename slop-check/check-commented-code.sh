#!/usr/bin/env bash
# Detects commented-out code blocks (dead code left in comments).
# Fails if any file has 3 or more consecutive // lines that look like code.
# Fix vs source kit: the line counter was declared `local` inside the loop and
# read before assignment, so `set -u` aborted on the first line of every file.

set -uo pipefail
FAIL=0
# Also fixed: the source pattern only saw code tokens at the start of the comment,
# so `// foo(a);` passed. A line ending in ; { } or a bare call now counts too.
CODE_RX='//[[:space:]]*([{}();=]|if[[:space:]]*\(|for[[:space:]]*\(|while[[:space:]]*\(|function|const |let |var |return |import |export |.*[;{}][[:space:]]*$|[A-Za-z_$][A-Za-z0-9_$.]*\([^)]*\)[[:space:]]*$)'

check_file() {
  local f="$1"
  local n=0 streak=0 block_start=0 line

  while IFS= read -r line || [[ -n "$line" ]]; do
    n=$((n+1))
    if [[ "$line" =~ ^[[:space:]]*// ]] && grep -qE "$CODE_RX" <<<"$line"; then
      streak=$((streak+1))
      [[ $streak -eq 1 ]] && block_start=$n
    else
      if [[ $streak -ge 3 ]]; then
        echo "✗ $f:$block_start: $streak consecutive commented-code lines"
        FAIL=$((FAIL+1))
      fi
      streak=0
    fi
  done < "$f"

  if [[ $streak -ge 3 ]]; then
    echo "✗ $f:$block_start: $streak consecutive commented-code lines"
    FAIL=$((FAIL+1))
  fi
}

mapfile -t files < <(find . -type f \
  \( -name '*.js' -o -name '*.jsx' -o -name '*.ts' -o -name '*.tsx' -o -name '*.mjs' -o -name '*.cjs' \) \
  -not -path '*/node_modules/*' -not -path './dist/*' -not -path './build/*' -not -path './.next/*' \
  -not -path './coverage/*' -not -path './.git/*')

for f in "${files[@]}"; do
  check_file "$f"
done

if [[ $FAIL -eq 0 ]]; then echo "PASS: no commented-out code blocks"; exit 0
else echo "FAIL: $FAIL block(s)"; exit 1; fi
