Here's what's actually missing to make the stack operational — not more catalog, but wiring that makes it fire without you typing anything.

Recommended next, in priority order

# Deliverable Why it matters Without it
1 CLAUDE.md templates — 4 files (MVP / agency / enterprise / content) The router skill only fires if the agent sees it. CLAUDE.md is what every session auto-loads. This is the trigger. You have to type "use production-stack-router" every session
2 install-stack.sh — one command, installs Tier 0 + default Tier 1 picks across Claude Code / Cursor / Codex Turns the install table into a real script instead of 15 copy-pastes Manual install, easy to miss a slot
3 Anti-slop gates as real checks — slop-check/ folder with banned-words.txt, check-prose.sh, eslint-slop.js, playwright-states.spec.ts §10 is currently prose. Prose gets ignored. CI gates don't. "Anti-slop" is a suggestion, not enforcement
4 verify-stack.sh — checks Tier 0 present, stack.lock.md filled, no conflict, docker healthy Run once before every session; fails loud if the stack is broken Silent misconfiguration

My pick: #1 + #4 together

Why: the CLAUDE.md is the entry point — it tells the agent which routing rows apply to this project, loads the stack.lock, and states the anti-slop contract at the top of every session. verify-stack.sh is its companion — run it first, fail fast if something's missing.

Together they close the loop: CLAUDE.md says what should be installed → verify-stack.sh proves it is → the router enforces it.

What the CLAUDE.md would contain (per type):

```markdown
# Project: <name> — <type>
## Stack (locked)
- Router: ~/.claude/skills/production-stack-router/SKILL.md
- Tier 0: superpowers, context7, claude-mem, anthropic-skills
- Tier 1: workflow=superpowers, design=ui-ux-pro-max, anti_slop_design=impeccable, ...
- Tier 2 enabled for this project: [marketing-skills, legal-pack]
## Routing rule
Read the Routing Table in SKILL.md §5 first. Execute the row. Do not search.
## Anti-slop contract
§10 applies to every deliverable. Run the gates before returning.
## Self-host decisions
NocoDB=self-host, Umami=self-host, ...
```

Then the agent reads it on session start and routes automatically — no prompt needed.

---
