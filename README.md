# production-grade-dev

One Agent Skill that carries every rule, checklist and gate from the ten `developer-skills` documents. It works on Claude Code, Codex, Cursor, Gemini CLI, OpenCode, Windsurf and Copilot Workspace. Other skills it names are optional accelerators. When a host cannot install one, the agent logs the skip and applies the inline standard (SKILL.md §15).

Zero runtime dependencies for the skill itself. The gates need `bash` and `python3` (stdlib only). The ESLint gate needs `eslint`, `@eslint/js` and `typescript-eslint` in JS/TS projects. Checklist commands name their tools (`curl`, `npx lighthouse`, Playwright, `gitleaks`, axe) where they are used.

## Install

This repository is the skill: `SKILL.md` sits at the root. Clone it into the folder your agent reads skills from, under the name `production-grade-dev`:

```bash
REPO=https://github.com/asfakulsiam/developer-skills.git
# Claude Code (user-wide)
git clone $REPO ~/.claude/skills/production-grade-dev
# Claude Code (project)
git clone $REPO .claude/skills/production-grade-dev
# Codex, Cursor, Gemini CLI, OpenCode, Windsurf, Copilot (Agent Skills format)
git clone $REPO .agents/skills/production-grade-dev
```

Then copy the gates into the project root, so hooks and CI can run them (use the path you cloned to):

```bash
SKILL=~/.claude/skills/production-grade-dev
cp -r $SKILL/slop-check $SKILL/scripts .
chmod +x scripts/*.sh slop-check/*.sh
npm i -D eslint @eslint/js typescript-eslint     # JS/TS projects only
```

`scripts/slop-check.sh` uses `./slop-check/` when it exists, else the skill's own copy.

## Trigger

The skill only fires if the agent sees it. Put this at the top of `AGENTS.md` (Codex, Cursor, Gemini CLI, OpenCode, Windsurf, Copilot) and `CLAUDE.md` (Claude Code). Adapted from priorityOrder.md:

```markdown
# Project: <name> (<type: MVP | agency | enterprise | content>)

## Stack (locked)
- Skill: production-grade-dev (read SKILL.md before any other step)
- Lock file: .agent/stack.lock.md
- Tier 0: superpowers, context7, claude-mem, anthropic-skills
- Tier 2 enabled for this project: [marketing-skills, legal-pack]

## Routing rule
Read SKILL.md §5 first. Execute the matching row. Do not search for other skills.

## Session start
Run `bash scripts/verify-stack.sh`. If it fails, fix the stack before any task.

## Anti-slop contract
SKILL.md §12 applies to every deliverable. Run `bash scripts/slop-check.sh --keep-going` before returning.

## Self-host decisions
<tool>=<self-host | cloud | desktop>, one line each, with the reason (SKILL.md §7).
```

## Local hook

`.pre-commit-config.yaml` (from slopCheck.md):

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

Install once: `pip install pre-commit && pre-commit install`.

## CI gate

`.github/workflows/slop-check.yml` (from slopCheck.md; the ESLint step now runs through the runner, which picks existing source folders):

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
        if: hashFiles('package-lock.json') != ''
        with: { node-version: "22", cache: "npm" }

      - run: npm ci
        if: hashFiles('package-lock.json') != ''

      - name: All static gates (prose, commented code, eslint, UI states)
        run: bash scripts/slop-check.sh --keep-going

      - name: Runtime Playwright states (optional)
        if: hashFiles('playwright.config.ts') != ''
        run: npx playwright test slop-check/playwright-states.spec.ts
```

`verify-stack.sh` stays a local hook: CI runners have no agent skills installed.

## The loop, closed

| Stage | What fires | On what |
|---|---|---|
| Session start | `AGENTS.md` / `CLAUDE.md` → SKILL.md → `verify-stack.sh` | every agent |
| Pre-install | SKILL.md §15 install step (skips unsupported hosts, logs to `.agent/install.log`) | every agent |
| On every commit | `.pre-commit-config.yaml` → `slop-check.sh` + `verify-stack.sh` | local, any agent |
| On every PR | `.github/workflows/slop-check.yml` | CI, any agent |
| Prose | banned words + regex patterns | all |
| Code | eslint + commented-code | all |
| UI | static state grep + optional Playwright | all |

Every gate exits 1 on failure. A deliverable that fails any gate is blocked locally, in CI and in the runtime test.

## What is in the folder

| Path | Holds |
|---|---|
| `SKILL.md` | Protocol, tiers, slots, conflicts, routing, standards, gates, enforcement, flow, anti-patterns, voice (§0 to §18) |
| `checklists/` | Copy, SEO, performance and security forms, each item with class, check command, result and evidence |
| `slop-check/` | Banned words and patterns, prose gate, ESLint config, commented-code gate, UI-state gate, Playwright spec |
| `scripts/` | `slop-check.sh` (runs every gate), `verify-stack.sh` (stack health at session start) |
| `reference/` | Full architecture standard, full database standard, state and transition design system with the UI checklists |

## Provenance

The ten source documents are kept in a private repository. This skill does not need them at runtime.

| Source file (lines) | Feeds |
|---|---|
| masterResource.md (737) | SKILL.md §2, §3.1, §6, §7, §13 (post-launch), §16; reference/architecture.md (pattern contract, roadmap) |
| productionstackrouter.md (434) | SKILL.md §0, §1 to §5, §7, §10, §12, §14, §15; reference/state-choreography.md §10 |
| masterCheckList.md (1300) | SKILL.md §11, §13, §14 (definition of done); checklists/ (all four); reference/state-choreography.md §11 to §15; reference/database.md |
| slopCheck.md (671) | SKILL.md §12, §17; slop-check/ (all seven files); scripts/slop-check.sh; this README (hook, CI, loop) |
| tireofskills.md (36) | SKILL.md §10; reference/state-choreography.md §1 to §9 |
| universalsystemdesign.md (890) | SKILL.md §8, §14, §15, §16; reference/architecture.md |
| databasoptimizations.md (721) | SKILL.md §9, §14; reference/database.md |
| beforelunchanywebapp.md (51) | SKILL.md §13 (pre-launch); §4.2 C20 |
| priorityOrder.md (36) | scripts/verify-stack.sh; this README (trigger template) |
| theoretical.md (42) | SKILL.md §15.1 (first-run proof, `DEMO_REPORT.md`, fix every bug in the file it lives in) |

## Changes from the source scripts

Bugs found while reading the source kit, fixed here:

| File | Source behaviour | Fix |
|---|---|---|
| `check-commented-code.sh` | `local n` read before assignment; `set -u` aborted on the first line of every file | Counters declared and set before the loop |
| `check-commented-code.sh` | Code tokens only matched at the start of the comment, so `// foo(a);` passed | Lines ending in `;`, `{`, `}` or a bare call also count |
| `check-commented-code.sh` | Header said "more than 3", code checked 3 or more | 3 or more (C12) |
| `check-ui-states.sh` | Bash associative array, random order, so `form-field.tsx` matched `form` or `field` between runs | Ordered list, most specific first |
| `check-ui-states.sh` | Opt-out comment advertised, never implemented | `slop-ignore-states: <states> -- <reason>` works and requires a reason |
| `check-ui-states.sh` | Missing nav, media, empty view, skeleton, focus-restore, live region, reduced motion, offline | Added, matching SKILL.md §10 |
| `scripts/slop-check.sh` | ESLint step ended in `\|\| true`, so it could never fail | Real exit code; fails loud when ESLint is missing |
| `scripts/slop-check.sh` | Linted a fixed `src/` glob | Lints whichever of `src app lib components pages` exist |
| `check-prose.py` | `--all` walked `node_modules` and build output | Skips vendored and build folders; adds `--copy` (0 em dashes) |
| `eslint-slop.config.mjs` | `no-explicit-any` and TODO/FIXME were warnings | Errors (C10, C11) |
| `playwright-states.spec.ts` | Layout-shift test hung when no loaded marker existed | Skips with a message |

## Licence

MIT for this skill. The licence rule in SKILL.md (no AGPL, GPL, Commons Clause or non-commercial code dependencies) covers code linked into your product. Tier 3 tools such as Documenso, Postiz and Listmonk (AGPL-3.0) or Paperless-ngx (GPL-3.0) run unmodified as separate services. Modifying or redistributing one needs a legal review (C19).
