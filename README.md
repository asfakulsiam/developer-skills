# Production Grade Dev

[![CI](https://github.com/asfakulsiam/developer-skills/actions/workflows/ci.yml/badge.svg)](https://github.com/asfakulsiam/developer-skills/actions/workflows/ci.yml)
![version](https://img.shields.io/badge/version-1.0.0-blue)
![license](https://img.shields.io/badge/license-MIT-green)
![dependencies](https://img.shields.io/badge/dependencies-0-brightgreen)

One strict, self-contained skill for coding agents. Install it once and the agent has every rule, checklist and gate it needs: no other skill is required.

Before any build, fix, design, database, architecture, copy, SEO, security or launch task, the skill makes the agent:

1. **Audit** the project and the request.
2. **Plan** the work and route it to one locked stack.
3. **Ask** the open questions and **wait for approval**.
4. **Build** against the inline standards: architecture, database, UI states, copy, SEO, performance, security.
5. **Gate** the result. Work that fails a gate is not handed back.

It works on Claude Code, Codex, Cursor, Gemini CLI, OpenCode, Windsurf, GitHub Copilot, Cline, Roo, Kiro, Goose, Amp, Zed and other agents that read Agent Skills.

## Install

### Any agent (recommended)

```bash
npx skills add asfakulsiam/developer-skills
```

The [skills CLI](https://github.com/vercel-labs/skills) detects your agents and installs the skill for each one. Useful flags:

```bash
npx skills add asfakulsiam/developer-skills -g                          # every project (user level)
npx skills add asfakulsiam/developer-skills -a claude-code -a cursor    # chosen agents only
npx skills add asfakulsiam/developer-skills --list                      # show the skill, install nothing
npx skills update production-grade-dev                                  # update later
```

### Claude Code plugin

```text
/plugin marketplace add asfakulsiam/developer-skills
/plugin install production-grade-dev@production-grade-dev
```

### Gemini CLI extension

```bash
gemini extensions install https://github.com/asfakulsiam/developer-skills
```

### Codex and Cursor plugins

The repository ships `.codex-plugin/plugin.json` and `.cursor-plugin/plugin.json`. Both point at `skills/`. Cursor also gets `rules/production-grade-dev.mdc`.

### Manual

Copy `skills/production-grade-dev/` into your agent's skills folder, for example `.claude/skills/production-grade-dev/` (project) or `~/.claude/skills/production-grade-dev/` (global).

### Chat tools without a shell

For ChatGPT, Claude.ai and other chat apps, upload or paste [`dist/production-grade-dev.md`](dist/production-grade-dev.md). It holds the whole skill in one file. Gate scripts cannot run there, so the agent applies each check by hand and reports it as manual.

## Use

Once installed, the skill loads on its own for matching tasks. To force it, start with:

```text
Use production-grade-dev. <your task>
```

To run the gates in a project and wire them into hooks and CI, follow [skills/production-grade-dev/README.md](skills/production-grade-dev/README.md).

## What is inside

| Path | Holds |
|---|---|
| [`SKILL.md`](skills/production-grade-dev/SKILL.md) | Protocol, tiers, slot locks, 21 conflict rulings, routing table, standards, gates, enforcement, execution flow, 35 anti-patterns, voice rules (§0 to §18) |
| [`checklists/`](skills/production-grade-dev/checklists/) | Copy (20), SEO (20), performance (20), security (161): each item has a class, a check command, a result and evidence |
| [`reference/`](skills/production-grade-dev/reference/) | Full architecture standard, database standard, state and transition design system |
| [`slop-check/`](skills/production-grade-dev/slop-check/) | 60 banned words, banned patterns, prose gate, ESLint slop config, commented-code gate, UI-state gate, Playwright state spec |
| [`scripts/`](skills/production-grade-dev/scripts/) | `slop-check.sh` runs every gate; `verify-stack.sh` checks stack health at session start |

The skill needs `bash` and `python3` (standard library only). The ESLint gate needs `eslint`, `@eslint/js` and `typescript-eslint` in JS/TS projects.

## Repository layout

```text
skills/production-grade-dev/   the skill (what npx skills add installs)
dist/                          single-file edition for chat tools
rules/                         Cursor and plain rules files
.claude-plugin/                Claude Code plugin and marketplace
.codex-plugin/                 Codex plugin
.cursor-plugin/                Cursor plugin
gemini-extension.json          Gemini CLI extension (loads GEMINI.md)
AGENTS.md                      rules for agents using or editing this repository
scripts/                       build-dist.py, check-repo.py
tests/run.sh                   gate self-test
```

## Development

```bash
python3 scripts/build-dist.py     # rebuild dist/ after editing the skill
python3 scripts/check-repo.py     # layout, front matter, versions, dist, prose, syntax
bash tests/run.sh                 # each gate passes clean input and fails slop
```

CI runs all three on every push and pull request. See [CONTRIBUTING.md](CONTRIBUTING.md) and [CHANGELOG.md](CHANGELOG.md).

## License

[MIT](LICENSE) © asfakulsiam. The licence rule inside the skill (no AGPL, GPL, Commons Clause or non-commercial code dependencies) covers code linked into your product. See SKILL.md C19.
