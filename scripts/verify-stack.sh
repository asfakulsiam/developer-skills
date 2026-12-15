#!/usr/bin/env bash
# verify-stack.sh: run at session start, from the project root.
# Checks (priorityOrder.md #4): Tier 0 present, stack.lock.md filled,
# no conflicting picks, Docker services healthy.
# A missing Tier 0 skill passes only if .agent/install.log records the skip (SKILL.md §15).

set -uo pipefail
LOCK=.agent/stack.lock.md
LOG=.agent/install.log
FAIL=0
fail() { echo "✗ $*"; FAIL=$((FAIL+1)); }
ok()   { echo "✓ $*"; }

found() {
  local name="$1" d
  for d in ~/.claude/skills ~/.claude/plugins .claude/skills ~/.agents/skills .agents/skills ~/.codex/skills ~/.cursor/skills ~/.gemini/skills; do
    [[ -e "$d" ]] && find "$d" -maxdepth 4 -iname "*${name}*" 2>/dev/null | grep -q . && return 0
  done
  return 1
}
mcp_has() {
  local f
  for f in ~/.claude.json .mcp.json .cursor/mcp.json ~/.codex/config.toml ~/.gemini/settings.json; do
    [[ -f "$f" ]] && grep -qi "$1" "$f" && return 0
  done
  return 1
}
# 1. Lock file and slots
SLOTS="workflow design motion anti_slop_design anti_slop_writing prompt compression research_code research_web research_social onboarding memory minimalism config"
if [[ ! -f "$LOCK" ]]; then
  fail "$LOCK missing (copy the template from SKILL.md §3)"
else
  for s in $SLOTS; do
    n=$(grep -cE "^${s}:" "$LOCK" || true)
    v=$(grep -E "^${s}:" "$LOCK" | head -1 | sed -E "s/^${s}:[[:space:]]*//; s/[[:space:]]+$//")
    if [[ "$n" -eq 0 || -z "$v" ]]; then fail "slot '$s' empty"
    elif [[ "$n" -gt 1 ]]; then fail "slot '$s' declared $n times (one per slot)"
    elif [[ "$v" == *","* || "$v" == *"+"* ]]; then fail "slot '$s' has more than one pick: $v"
    fi
  done
  get() { grep -E "^$1:" "$LOCK" | head -1 | sed -E "s/^$1:[[:space:]]*//; s/[[:space:]]+$//" | tr '[:upper:]' '[:lower:]'; }
  wf=$(get workflow); asw=$(get anti_slop_writing); cmp=$(get compression); cfg=$(get config)
  mem=$(get memory); des=$(get design); asd=$(get anti_slop_design)

  # 2. Conflict matrix (SKILL.md §4)
  [[ "$asw" == humanizer && "$cmp" == caveman ]] && fail "conflict: caveman + humanizer"
  [[ "$wf" =~ ^(bmad|gstack|gsd)$ ]] && found superpowers \
    && fail "conflict: Tier 0 superpowers is installed, workflow=$wf"
  [[ "$cfg" == ecc && ( "$wf" != none || "$mem" != none ) ]] && fail "conflict: ECC + core slots (set workflow/memory to none)"
  [[ "$mem" == claude-mem && "$wf" == gsd ]] && fail "conflict: claude-mem + GSD memory"
  [[ "$des $asd" =~ (hallmark.*ui-ux-pro-max|ui-ux-pro-max.*hallmark) ]] && fail "conflict: hallmark + ui-ux-pro-max (both define palette and type)"
  [[ "$des" == astryx && "$asd" == shadcn ]] && fail "conflict: astryx + shadcn generation"
  [[ "$des" == "$asd" && "$des" != none ]] && fail "design and anti_slop_design are the same skill: $des"

  # 3. Tier 3 decisions: every tool block has decision + reason
  tools=$(grep -cE "^tool:" "$LOCK" || true)
  decs=$(grep -cE "^decision:[[:space:]]*(self-host|cloud|desktop)" "$LOCK" || true)
  reas=$(grep -cE "^reason:[[:space:]]*[^[:space:]]" "$LOCK" || true)
  [[ "$tools" -ne "$decs" || "$tools" -ne "$reas" ]] && fail "Tier 3: $tools tool(s), $decs decision(s), $reas reason(s)"
  [[ $FAIL -eq 0 ]] && ok "stack.lock.md complete, no conflicts"
fi

# 4. Tier 0 present, or skip logged
for t in superpowers claude-mem context7 anthropic; do
  if { [[ $t == context7 ]] && mcp_has context7; } || found "$t"; then ok "Tier 0: $t"
  elif [[ -f "$LOG" ]] && grep -qi "$t" "$LOG"; then echo "! Tier 0: $t skipped (logged in $LOG); inline fallback applies"
  else fail "Tier 0: $t not found and no skip logged in $LOG"
  fi
done

# 5. Docker health (only if Docker is in use)
if command -v docker >/dev/null && docker info >/dev/null 2>&1; then
  bad=$(docker ps --filter health=unhealthy --format '{{.Names}}')
  [[ -n "$bad" ]] && fail "unhealthy containers: $bad" || ok "docker: no unhealthy containers"
fi

if [[ $FAIL -eq 0 ]]; then echo "PASS: stack verified"; exit 0
else echo "FAIL: $FAIL problem(s)"; exit 1; fi
