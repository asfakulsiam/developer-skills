#!/usr/bin/env bash
# Static state-coverage gate. Fails if a component file misses a required state.
# Matrix = SKILL.md §10 (union of slopCheck.md, masterCheckList.md, tireofskills.md).
#
# Changes vs source kit:
#  - Ordered matching (bash assoc arrays iterate in random order, so
#    "form-field.tsx" could match "form" or "field" from run to run).
#  - Added nav, media, empty view, skeleton, focus-restore, live region,
#    reduced-motion for animated files, app-level offline + reduced-motion.
#  - The advertised opt-out comment now works:
#      // slop-ignore-states: loading,error -- <one-line reason>
#
# A state counts as covered if the file contains any of its marker tokens
# (alternatives separated by |), as a word, data-state, aria-*, is-*, or :pseudo.

set -uo pipefail
FAIL=0

# "filename regex" = "state tokens" (first match wins, most specific first)
MATRIX=(
  "modal|dialog|drawer|sheet=open closed focus-trap|focustrap|trapfocus focus-restore|restorefocus|returnfocus|finalfocus close-on-esc|escape|onescapekeydown"
  "toast|alert|banner|snackbar=success error info dismiss aria-live|role=.status|role=.alert"
  "input|field|select|textarea|combobox=hover focus-visible error disabled loading|aria-busy"
  "form=loading|pending|submitting|aria-busy success error disabled"
  "button|btn=hover focus-visible active disabled loading|pending|aria-busy"
  "card=hover loading skeleton error empty"
  "list|table|grid=hover loading skeleton empty error"
  "nav|menu|tabs=hover focus-visible active|aria-current"
  "image|img|media|video|avatar=loading|placeholder loaded|onload|complete error|onerror"
  "empty=empty"
)
ANIM_RX='transition|animate|framer-motion|@keyframes|motion\.'
RM_TOKENS='prefers-reduced-motion|motion-reduce|usereducedmotion|reduced-motion'

covered() {  # $1 file, $2 token alternation
  local t="$2"
  grep -qiE "(data-state=['\"]?(${t})|state[[:space:]]*[:=][[:space:]]*['\"](${t})|aria-(${t})|is-(${t})|:(${t})|\\b(${t})\\b)" "$1"
}

check_file() {
  local f="$1" base required="" entry key ignored="" missing=()
  base=$(basename "$f" | tr '[:upper:]' '[:lower:]')
  for entry in "${MATRIX[@]}"; do
    key="${entry%%=*}"
    if [[ "$base" =~ ($key) ]]; then required="${entry#*=}"; break; fi
  done
  if grep -qiE "$ANIM_RX" "$f"; then required="$required $RM_TOKENS"; fi
  [[ -z "${required// /}" ]] && return

  # opt-out: slop-ignore-states: a,b -- reason
  local optline
  optline=$(grep -oiE 'slop-ignore-states:[^*]*' "$f" | head -1 || true)
  if [[ -n "$optline" ]]; then
    if [[ "$optline" != *"--"* || -z "$(sed -E 's/.*--[[:space:]]*//' <<<"$optline")" ]]; then
      echo "✗ $f: slop-ignore-states needs a reason after --"; FAIL=$((FAIL+1)); return
    fi
    ignored=$(sed -E 's/slop-ignore-states:[[:space:]]*//; s/[[:space:]]*--.*//; s/,/ /g' <<<"$optline" | tr '[:upper:]' '[:lower:]')
  fi

  local state first
  for state in $required; do
    first="${state%%|*}"
    [[ " $ignored " == *" $first "* ]] && continue
    covered "$f" "$state" || missing+=("$first")
  done

  if [[ ${#missing[@]} -gt 0 ]]; then
    echo "✗ $f: missing states: ${missing[*]}"
    FAIL=$((FAIL+1))
  fi
}

mapfile -t files < <(find . -type f \
  \( -name '*.tsx' -o -name '*.jsx' -o -name '*.vue' -o -name '*.svelte' \) \
  -not -name '*.test.*' -not -name '*.spec.*' -not -name '*.stories.*' \
  -not -path '*/node_modules/*' -not -path './dist/*' -not -path './.next/*' \
  -not -path './build/*' -not -path './coverage/*')

for f in "${files[@]}"; do
  check_file "$f"
done

# App-level states: offline handling and a global reduced-motion rule.
if [[ ${#files[@]} -gt 0 ]]; then
  mapfile -t src < <(find . -type f \
    \( -name '*.tsx' -o -name '*.jsx' -o -name '*.ts' -o -name '*.js' -o -name '*.vue' -o -name '*.svelte' -o -name '*.css' -o -name '*.scss' \) \
    -not -path '*/node_modules/*' -not -path './dist/*' -not -path './.next/*' -not -path './build/*' -not -path './slop-check/*')
  if [[ ${#src[@]} -gt 0 ]]; then
    grep -qiE "navigator\.online|['\"]offline['\"]|usenetworkstate|useonline" "${src[@]}" \
      || { echo "✗ app: no offline handling found (navigator.onLine / 'offline' event)"; FAIL=$((FAIL+1)); }
    grep -qiE "$RM_TOKENS" "${src[@]}" \
      || { echo "✗ app: no prefers-reduced-motion handling found"; FAIL=$((FAIL+1)); }
  fi
fi

if [[ $FAIL -eq 0 ]]; then
  echo "PASS: all interactive components declare required states"
  exit 0
else
  echo "FAIL: $FAIL problem(s)"
  echo "Add the missing states, or opt out with a reasoned comment:"
  echo "  // slop-ignore-states: loading,error -- <one-line reason>"
  exit 1
fi
