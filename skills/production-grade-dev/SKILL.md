---
name: production-grade-dev
description: Use first, before any build, fix, design, database, architecture, copy, SEO, security or launch task on a website or web app, when the result must be production-grade instead of AI-default. It forces an audit, a plan and an approval gate, routes the task to one locked stack, then blocks delivery until the inline standards, checklists and slop gates pass.
license: MIT
metadata:
  author: asfakulsiam
  version: 1.0.0
  repository: https://github.com/asfakulsiam/developer-skills
---

# production-grade-dev

One skill. Every rule it needs is in this folder. Other skills are optional accelerators: if the host cannot install one, log it and apply the inline standard instead (§15).

Tags used on every rule:

| Tag | Meaning | Who enforces |
|---|---|---|
| `[M]` | Mechanical gate. A script, grep or command can fail it. | `scripts/slop-check.sh`, the check column in `checklists/` |
| `[H]` | Human gate. Needs judgement. Record evidence. | Reviewer, with file path, screenshot or output as proof |
| `[ ]` | Awareness rule. Shapes decisions. No pass/fail. | The agent, during planning |

Precedence when two rules collide (higher wins, always):

1. Security
2. Data integrity and reliability
3. Correctness
4. Performance
5. Developer experience
6. Aesthetics

When two rules disagree at the same level, the stricter one wins. The resolved conflicts are listed in §4.2.

---

## §0 Non-negotiable protocol

Read this before anything else. Each rule is a gate.

1. `[M]` Tier 0 first. Install or confirm Tier 0 (§2) before any other action. If the host cannot install it, log the skip in `.agent/install.log` and apply the inline fallback named in §2. Never skip Tier 0 because the task is small.
2. `[M]` One skill per Tier 1 slot. Log every pick in `.agent/stack.lock.md` before executing.
3. `[M]` No duplicates. Two skills in one slot is a failure. Remove the weaker one at once and log a one-line reason.
4. `[H]` No Tier 2 skill without a task. State the task it serves before you invoke it.
5. `[M]` No invented skill names. If a name is not in this file, it does not exist. Do not search the web for "best skill for X"; §5 is the answer.
6. `[M]` Check the conflict matrix (§4) before combining anything.
7. `[H]` Declare paid vs self-host for every Tier 3 tool used, in the log format of §7.
8. `[M]` Run the anti-slop gates (§12) on every deliverable before returning it. A deliverable that fails a gate is not returned. Fix it or refuse. Never return it with a note saying "this could be improved."

Fast execution rule `[ ]`: when a task maps to a row in §5, execute that row. Do not browse or weigh alternatives. The row is the answer.

Approval rule `[H]`: audit and plan come before code. Present the plan, then wait for explicit approval (§15 step 8). Once approved, make routine technical choices yourself; stop again only for the hard stops in §14.

---

## §1 Tier system

| Tier | Meaning | MUST | MUST NOT |
|---|---|---|---|
| 0 | Foundation. Always on. | Install. Keep enabled. | Skip for any task size. |
| 1 | Slot locks. One per category. | Pick exactly one per slot. Log it. | Mix two in a slot. |
| 2 | Situational. Task-specific. | Install only when a §5 row calls for it. Name the task. | Install "just in case." |
| 3 | Self-hosted SaaS replacements. | Decide paid vs self-host per §7 and log it. | Self-host everything on day one. |
| 4 | Reference: patterns and checklists (§8 to §13). | Read and apply. | Install anything for it. |

---

## §2 Tier 0: foundation (always on)

| Skill | What | When | Install | Replaces | Alternatives | Fallback if host cannot install |
|---|---|---|---|---|---|---|
| Superpowers (`obra/superpowers`) | Planning, TDD, systematic debugging, subagent-driven development | Every non-trivial task, before any code | `/plugin marketplace add obra/superpowers-marketplace` then `/plugin install superpowers@superpowers-marketplace` | Ad-hoc "just write the code" prompting | BMAD, GStack, GSD (Tier 1 workflow slot; never together with Superpowers, §4) | §15 flow: audit, plan, approval, tests for happy and failure path |
| Context7 (`upstash/context7`) | MCP server with live, version-exact library docs | Any API you are not 100% sure of | `claude mcp add context7 -- npx -y @upstash/context7-mcp` | Guessing from stale training data | Fetch the official docs page; `mcp-builder` to build a doc server | Read the official docs for the exact installed version before use |
| Claude-Mem (`thedotmack/claude-mem`) | Persistent memory across sessions; works with Claude Code, Cursor, Codex, Gemini, Copilot, OpenCode | Every session on a multi-session project | `npx claude-mem install` or `/plugin marketplace add thedotmack/claude-mem` then `/plugin install claude-mem` | Re-pasting "here is what we did last time" | Hand Off (Matt Pocock) | Keep `HANDOVER.md` current: done, in progress, next, known issues, how to resume |
| Agent Skills, Anthropic (`anthropics/skills`) | Open skill format plus `docx`, `pdf`, `pptx`, `xlsx`, `frontend-design`, `webapp-testing`, `mcp-builder`, `skill-creator`, `internal-comms` | Always: it is the baseline | `/plugin marketplace add anthropics/skills` then `/plugin install document-skills@anthropic-agent-skills` and `/plugin install example-skills@anthropic-agent-skills`; one skill: `npx skills add https://github.com/anthropics/skills --skill frontend-design` | Nothing; it is the standard | None | This skill's own format |

Health check `[M]`: ask the agent `help me plan this feature`. If Superpowers responds, Tier 0 is live. `scripts/verify-stack.sh` checks the files.

Install patterns per host `[ ]`:

| Host | Skill install | Plugin install | MCP install |
|---|---|---|---|
| Claude Code | `npx skills add <owner>/<repo>` | `/plugin marketplace add <owner>/<repo>` then `/plugin install <name>` | `claude mcp add <name> -- <command>` |
| Cursor | `npx skills add <owner>/<repo> -g` | none | `.cursor/mcp.json` |
| Codex | `npx skills add <owner>/<repo>` | none | `~/.codex/config.toml` |
| Gemini CLI | `gemini skills install <repo> --path <dir>` | none | `settings.json` |
| Any agent (Copilot, Aider, Windsurf, OpenCode) | `pip install skilz` then `skilz install <owner>_<repo>/<skill>`; add `--agent <name>` and `--project` if sandboxed | none | host config file |

Prefer `npx skills add` over `git clone` `[ ]`: it handles symlinks, updates and multi-host installs. Manual install for any skill: clone, copy each folder that holds a `SKILL.md` into `.claude/skills/<name>/` (project) or `~/.claude/skills/<name>/` (global), confirm it is detected. If install fails, read that skill's `SKILL.md` directly and follow it. Before installing any package, check it is legitimate (name, publisher, downloads) so a tool does not become a malicious package `[H]`.

---

## §3 Tier 1: slot locks (exactly one per slot)

Declare one pick per slot in `.agent/stack.lock.md` before executing `[M]`. A later change replaces the earlier pick with a one-line reason.

| Slot | Default pick | Also acceptable | Never pick together | Why |
|---|---|---|---|---|
| workflow | Superpowers | BMAD · GStack · GSD | Any two of these. Superpowers is Tier 0, so the alternates apply only on a host where Superpowers cannot run. | Each defines planning cadence; two contradict |
| design | UI UX Pro Max | Hallmark · Taste · Impeccable · Unslop · Astryx | Any two as design authority | Each defines aesthetic direction |
| motion | asfakulsiam-motomation-design | Hairline | none | Only two motion skills exist; motomation is the full system |
| anti_slop_design | Impeccable | Hallmark · Unslop · Taste | Any two | Each has its own slop detector; two fight |
| anti_slop_writing | Anti-AI Writing | Humanizer | Both | Anti-AI strips structures; Humanizer rewrites patterns |
| prompt | Prompt Master | Grill Me (clarify) · Opus or Fable Optimizer (polish) | Opus Optimizer with Fable Optimizer | Optimizers are target-model specific |
| compression | Headroom (tool output) | Caveman (chat brevity) | Both at once | Double compression loses facts |
| research_code | Graphify | none | Graphify with Understand on the same repo and task | Structure map |
| research_web | Agent Reach | none | none | Live web, social, podcast, GitHub sources |
| research_social | Last 30 Days | none | none | Time-boxed trend research |
| onboarding | Understand | Graphify | none on separate tasks | Understand builds the mental model; Graphify maps structure |
| memory | Claude-Mem | Hand Off | Claude-Mem with GSD memory | Mem is automatic; Hand Off is manual |
| minimalism | Karpathy Skills | Ponytail | Both | Same job |
| config | none (Tier 0 already holds Superpowers and Claude-Mem) | ECC, only as a full replacement of Tier 0 workflow and memory | ECC with anything in the core slots; the source "Superpowers + Claude-Mem + GSD" combo (GSD collides with Superpowers and Claude-Mem, §4.2 C7) | ECC already contains the core |

Lock file format, written to `.agent/stack.lock.md`:

```
workflow: superpowers
design: ui-ux-pro-max
motion: asfakulsiam-motomation-design
anti_slop_design: impeccable
anti_slop_writing: anti-ai-writing
prompt: prompt-master
compression: headroom
research_code: graphify
research_web: agent-reach
research_social: last-30-days
onboarding: understand
memory: claude-mem
minimalism: karpathy-skills
config: none
```

### §3.1 Slot catalog: what, when, install

| Skill (repo) | What | When | Install |
|---|---|---|---|
| BMAD Method (`bmad-code-org/BMAD-METHOD`) | CEO, PM, Architect, Dev, QA as structured agent roles; v7 on the Agent Skills format | Greenfield builds, multi-week projects, teams that want ceremony | `npx bmad-method install` (Node 22+), then `bmad setup` |
| GStack (`garrytan/gstack`) | 23 tools; agent plays CEO, Designer, Eng Manager, Release Manager, Doc Engineer, QA via `/office-hours`, `/review`, `/qa`, `/browse` | Solo founder or small team wanting a shipping cadence | `git clone --single-branch --depth 1 https://github.com/garrytan/gstack.git ~/.claude/skills/gstack && cd ~/.claude/skills/gstack && ./setup`, then add a gstack section to `CLAUDE.md` |
| GSD (`gsd-build/get-shit-done`) | Meta-prompting, context engineering, spec-driven development; skips optional steps | Superpowers-style rigor without the plugin weight | `npx skills add gsd-build/get-shit-done` |
| ECC (`affaan-m/ECC`) | 68 agents, 286 skills, memory optimization, continuous learning, security scanning | Batteries-included Claude Code setup | `npx skills add affaan-m/ECC` |
| Caveman (`JuliusBrussee/caveman`) | Terse "caveman" speech that keeps information; up to 87% token savings | Long sessions, cost-sensitive work, full context | `npx skills add JuliusBrussee/caveman` |
| Headroom (`LIghtJUNction/headroom`) | Compresses tool output, logs, files, RAG chunks before the model; 20% savings for coding agents, 60 to 95% for JSON | Agent drowning in verbose tool output | `npx skills add LIghtJUNction/headroom` |
| Karpathy Skills (`multica-ai/andrej-karpathy-skills`) | Guardrails: Think Before Coding, Simplicity First, Surgical Changes, Goal-Driven Execution | Agent over-engineering or making unneeded edits | `npx skills add multica-ai/andrej-karpathy-skills` |
| Ponytail (`DietrichGebert/ponytail`) | "Laziest senior dev in the room": the best code is code not written | Agent adding abstractions nobody asked for | Single-prompt install from the repo README |
| Matt Pocock Skills (`mattpocock/skills`) | `grill-me`, `write-a-skill` (now `writing-great-skills`), `handoff`, TDD, bug diagnosis, domain modeling | Rigorous engineering discipline | `npx skills@latest add mattpocock/skills`, then `/setup-matt-pocock-skills` once per repo; VS Code: Chat: Install Plugin From Source with the repo URL |
| Graphify (`Graphify-Labs/graphify`) | Codebase, docs, SQL schemas, PDFs into a queryable knowledge graph; local AST parsing; no vector store | Large repo onboarding, impact analysis, "who calls X" | `uv tool install graphifyy` (double y), `graphify install`, then `graphify map ./repo` |
| Agent Reach (`Panniantong/Agent-Reach`) | One entry `agent-reach <channel> <action>` for web, social, podcasts, GitHub, YouTube, V2EX | Research needing live external sources | `pip install "https://github.com/Panniantong/agent-reach/archive/main.zip"` then `agent-reach install --env=auto`; or `uv tool install https://github.com/Panniantong/Agent-Reach/releases/latest/download/agent-reach.zip && agent-reach setup` |
| Understand (`Egonex-AI/Understand-Anything`) | Traceable mental model of how code works now and why it became this way | First day on a codebase; before a risky refactor | `npx skills add Egonex-AI/Understand-Anything` |
| Last 30 Days (`mvanhorn/last30days-skill`) | Reddit, X, YouTube, HN, Polymarket and web for the last 30 days, with a cited summary | Trend checks, competitive research | `npx skills add mvanhorn/last30days-skill` |
| UI UX Pro Max (`nextlevelbuilder/ui-ux-pro-max-skill`) | 50+ styles, 161 palettes, 57 font pairings, 99 UX guidelines, 25 chart types, 10+ stacks | UI work needing a coherent design system | `npm install -g uipro-cli` then `uipro init --ai claude` |
| Hallmark (`Nutlope/hallmark`) | 50 design themes, 57-gate slop test, hard aesthetic floor | Output looks like every other AI website | `npx skills add nutlope/hallmark -g` or `/plugin marketplace add nutlope/hallmark` then `/plugin install hallmark@hallmark`; browser checks need `npm i -g puppeteer-core` plus Chrome |
| Taste (`Leonxlnx/taste-skill`) | Infers direction from the brief, three knobs plus hard rules for layout, motion, density; browser checks before delivery | Agent should choose a direction, not default | `npx skills add Leonxlnx/taste-skill` |
| Impeccable (`pbakaus/impeccable`) | Design vocabulary (polish, bolder, critique, audit), 63-rule slop detector, P0 to P3 findings | Design review before shipping any UI | `npx impeccable install` then `/impeccable init` |
| Unslop (`heydamir/unslop`, CC BY 4.0, keep attribution) | Finds slop first (purple gradients, glows, emoji labels), rebuilds each screen pass by pass | Existing vibecoded UI that must look designed | `npm install -D playwright && npx playwright install chromium`, then install as plugin or copy the skill folder |
| Astryx (`meta/astryx`) | Meta's React design system: 150+ accessible components, built-in MCP server | Production component system, not a style guide | Via MCP: connect the docs site or `astryx mcp` |
| 21st MCP (`21st-dev/magic-mcp`) | Search 10,000+ React/Tailwind components into the editor | A specific component fast (Tier 2 in the UI row) | `npx @21st-dev/cli@latest init --client <cursor\|claude\|vscode\|windsurf\|codex>`; API key at 21st.dev/mcp |
| Hairline (`lucasmarkes/hairline`) | 33 isometric line figures that react to the pointer; React and any DOM | A light interactive visual instead of a hero illustration | `npm i @lucasmarkes/hairline` |
| asfakulsiam-motomation-design (`asfakulsiam/asfakulsiam-motomation-design`) | Motion-first web design: art direction, build, validation | Motion design, not only static layout | `npx skills add asfakulsiam/asfakulsiam-motomation-design` |
| Anthropic design skills (`anthropics/skills`) | `frontend-design` (React + Tailwind UI), `web-artifacts-builder` (single-file shadcn artifacts), `canvas-design` (PNG/PDF art), `algorithmic-art` (seeded p5.js), `slack-gif-creator` (128×128 GIFs) | Baseline design taste before community packs | `npx skills add anthropics/skills --skill frontend-design` (same pattern per skill) |
| ai-design-skills (`elayadesign/ai-design-skills`) | `landing-page-design` (visual system plus conversion copy), `figma-designer` (variables, auto-layout, named styles) | Landing pages, Figma to code (Tier 2 in the landing row) | `npx skills add elayadesign/ai-design-skills -g`; manual: clone to `/tmp`, copy `skills/<name>` into `.claude/skills/` |
| Prompt Master (`nidhinjs/prompt-master`) | Turns a messy brain-dump into a clean task spec | Before any complex task | `npx skills add https://github.com/nidhinjs/prompt-master --skill prompt-master` or clone to `~/.claude/skills/prompt-master` |
| Grill Me (`mattpocock/skills` → `grill-me`) | Keeps asking until the idea is clear; walks every branch | Vague idea to stress-test | Part of `mattpocock/skills` |
| How To (community) | Maps the exact execution steps when you do not know what to ask | Unfamiliar domain | Verify the current repo before use; no repo is pinned, so it has no routing row |
| Opus Optimizer (`CheswickDEV/claude-opus-5.5-prompt-optimizer`) | Rewrites a prompt for Claude Opus 5.5; recommends API parameters from Anthropic docs | Targeting Opus 5.5 | `/prompt-opus55 <raw prompt>` |
| Fable Optimizer (`sktjgudals/fable-5-2-prompting`) | Audits prompts, `CLAUDE.md`, skills and harnesses for Claude Fable 5.2; symptom lookup and audit modes | On Fable 5.2 and behaviour is off | `/plugin marketplace add sktjgudals/fable-5-2-prompting` then `/plugin install fable-5-2-prompting@fable-5-2-prompting` |
| Personal Voice (`alicejt/personal-voice`) | Interviews you, then keeps your voice across email, X, blogs, LinkedIn while screening slop | Customer-facing writing (Tier 2 in marketing copy) | `git clone https://github.com/alicejt/personal-voice.git ~/.claude/skills/personal-voice`, then "Interview me to create my personal voice profile" |
| Anti-AI Writing (`avectats7/anti-ai-writing`) | Strips banned words, phrases and structures (em dashes, rule of three, bold bullet titles); returns rewrite plus diagnosis | Any draft that smells like AI | `npx skills add avectats7/anti-ai-writing` |
| Write a Skill (`mattpocock/skills` → `writing-great-skills`) | Builds, tests, improves skills from a reused prompt | You keep re-pasting a prompt | Part of `mattpocock/skills`; alternative: Anthropic `skill-creator` |
| Hand Off (`mattpocock/skills` → `handoff`) | Compresses the chat into a handoff document | Context full; switching sessions | Part of `mattpocock/skills` |

---

## §4 Conflict matrix

### §4.1 Never combine (from the router)

| Combination | Why it breaks | Use instead |
|---|---|---|
| Caveman + Humanizer | Caveman strips grammar; Humanizer rewrites grammar | Caveman for chat; Humanizer for prose |
| Hallmark + UI UX Pro Max | Both define palette and type systems | Pick one as authority |
| Hallmark + Taste + Impeccable | Three design directors, one canvas | One as authority, one as reviewer |
| Anti-AI + Humanizer | Both rewrite the same paragraph | One per deliverable (§4.2 C5) |
| Superpowers + BMAD | Two planning ceremonies | One framework |
| Superpowers + GStack | Two slash-command systems | One framework |
| ECC + anything in a core slot | ECC already contains the core | ECC alone |
| Astryx + shadcn generation | Two component libraries | Astryx as system, shadcn for gaps only |
| Opus Optimizer + Fable Optimizer | Different target models | Match the model in use |
| Claude-Mem + GSD memory | Duplicate stores | Claude-Mem |
| Graphify + Understand, same repo, same task | Redundant | Pick by task: structure vs mental model |

### §4.2 Resolved conflicts between source files

Resolution rule: higher precedence wins; at equal precedence the stricter rule wins.

| ID | Rule A | Rule B | Resolution and reason |
|---|---|---|---|
| C1 | Copy checklist: no em dashes in body text | `check-prose.py`: em dash at most 8 per 1000 words | Both kept, different scope. Site copy: zero (`check-prose.py --copy`). Markdown docs: at most 8 per 1000. |
| C2 | Router: 12 states, no "optimistic" | State spec: lists "optimistic" too | Union: 12 baseline states plus optimistic where a mutation is optimistic. Stricter. |
| C3 | Catalog: every app defaults to one of five distributed patterns | System design standard: modular monolith is the default | Modular monolith. Reliability ranks above everything the five patterns buy; distributed patterns need proven need. |
| C4 | Enterprise row: workflow=bmad; greenfield row: "BMAD or GStack if you want ceremony" | Tier 0: Superpowers always on; matrix: never Superpowers with BMAD or GStack | Superpowers stays. Two NEVER/MUST rules outrank one optional row entry. BMAD/GStack only on a host where Superpowers cannot run. |
| C5 | Content row: anti_slop_writing=anti-ai plus Tier 2 Humanizer | Slot lock and matrix: never Anti-AI with Humanizer | One per deliverable. The NEVER rule is stricter than the row. |
| C6 | Onboarding row: Understand plus Graphify | Matrix: not both on the same repo and task | Run Graphify only as a separate task (structure map). |
| C7 | Config slot alternative: Superpowers + Claude-Mem + GSD | Workflow slot: never two frameworks; matrix: never Claude-Mem with GSD memory | Config defaults to none. The combo is invalid. |
| C8 | Checklist Part 5: decide technical choices yourself, do not stop to ask | System design §24 and database standard: present plan, implement only after approval; stop before destructive change | One approval gate on the plan, plus hard stops (§14). Routine choices inside the approved plan need no new question. |
| C9 | Checklist Part 6: push built-but-untested work early | Router: never ship a deliverable that fails the gates; system design: never auto-deploy unreviewed changes | Untested work goes only to a feature branch, commit marked "not tested". Main and production require all gates. |
| C10 | Router: no `any` unless justified | ESLint config: `no-explicit-any` is a warning | Error. Justify with `// eslint-disable-next-line @typescript-eslint/no-explicit-any -- <reason>`. |
| C11 | ESLint config: TODO/FIXME warn, "must reference a ticket" | Definition of done: no TODOs in the repo | Error. No TODO, FIXME, XXX or HACK ships. |
| C12 | `check-commented-code.sh` header: more than 3 lines | Its code and this spec: 3 or more | 3 or more consecutive commented-code lines fail. |
| C13 | State spec: only transform and opacity | Motion checklist: clip-path allowed with a performance check and static fallback | Transform and opacity only. Stricter. |
| C14 | State spec: reduced motion degrades to instant or fade | Motion checklist: a designed still, not "animations off"; runtime spec expects 0s | Reduced motion = a designed static layout with instant state changes (0s). Stricter. |
| C15 | State spec: 60fps budget | Motion checklist: p95 frame at most 20ms desktop, 25ms mobile at 4× CPU throttle | Both. 16.7ms per frame is the design budget; the p95 numbers are the hard fail line. |
| C16 | Catalog: post-launch checklist after every deploy | Pre-launch list: before launch | Both: run before launch and after every deploy. |
| C17 | Catalog: use cloud until data or cost forces self-host | Router §9: self-host by default for tools used more than 6 months | Router §9 order. Its steps 1, 3 and 4 encode the data, cost and lock-in forces; decide per tool, never all at once. |
| C18 | Catalog: service page at `/services/<service>` | Router: `/<service>/<area>` | Either path passes the SEO slug rules. Pick one per site and keep it. The title pattern `<Service> in <Serving Area>` is mandatory. |
| C19 | Stack checklist: no AGPL, GPL, Commons Clause, non-commercial | Tier 3 list includes AGPL/GPL tools (Documenso, Postiz, Listmonk AGPL-3.0; Paperless-ngx GPL-3.0 per GitHub) | The licence rule covers code dependencies linked into your product. Tier 3 tools run unmodified as separate services. Modifying or redistributing one is a `[H]` legal review. |
| C20 | Pre-launch repo list: `tt-ali/archify` | Catalog and router: `tt-a1i/archify` | `tt-a1i/archify` (GitHub returns 404 for `tt-ali`). |
| C21 | Router rows with "—" in the Tier 0 column | Router rule 1 and NEVER list: never skip Tier 0 | Tier 0 stays installed for every row. The column only names which Tier 0 tools the row exercises. |

---

## §5 Routing table (task → exact stack)

Execute the row as written, with the §4.2 corrections applied. State the row you used `[M]`. If a task has no row: stop and ask the user. Never improvise a stack.

| Task | Tier 0 used | Tier 1 pick | Tier 2 (add if needed) | Self-host (if relevant) |
|---|---|---|---|---|
| New feature / bug fix | Superpowers + Context7 | workflow=superpowers · minimalism=karpathy | none | none |
| Greenfield product (MVP) | Superpowers + Context7 + Claude-Mem | workflow=superpowers · design=ui-ux-pro-max · prompt=prompt-master | none (BMAD/GStack removed, C4) | NocoDB, Twenty, Umami, Formbricks |
| Agency / client work | Superpowers + Context7 | workflow=superpowers · design=hallmark · anti_slop_design=impeccable (authority + reviewer) | Marketing Skills (full) · Legal pack | Ghost, Listmonk, Postiz |
| Enterprise / regulated | Superpowers + Context7 | workflow=superpowers (C4) · design=astryx · anti_slop_design=impeccable | Finance pack · Legal pack · Cloudflare security-audit-skill | Twenty, Documenso, Nextcloud, Chatwoot |
| Solo founder / ship fast | Superpowers + Context7 | workflow=superpowers · design=ui-ux-pro-max | Marketing Skills (all) | NocoDB, Twenty, InvoiceNinja |
| Content / media | Superpowers + Context7 | workflow=superpowers · anti_slop_writing=anti-ai | OpenMontage or Hyperframes (Humanizer removed, C5) | Ghost, Listmonk, Cap, Postiz |
| Security research (authorized) | Superpowers + Context7 | research_code=graphify | Claude-Red · REA | none |
| Security audit (defensive) | Superpowers + Context7 | none | Cloudflare security-audit-skill | none |
| Codebase onboarding | Context7 | onboarding=understand | Graphify for a structure map, as a separate task (C6) | none |
| UI work (new screen) | Superpowers | design=ui-ux-pro-max · anti_slop_design=impeccable · motion=motomation-design | 21st MCP for components · Hairline for interactive figures | none |
| Design review | none beyond install | anti_slop_design=impeccable | Unslop if the existing UI is sloppy | none |
| Landing page | Superpowers | design=ui-ux-pro-max · anti_slop_writing=anti-ai | elayadesign ai-design-skills · Marketing Skills (copywriting, cro) | none |
| Prompt authoring | none beyond install | prompt=prompt-master | Grill Me (clarify) · Opus or Fable Optimizer (polish) | none |
| Marketing copy | none beyond install | anti_slop_writing=anti-ai | Marketing Skills (copywriting, social, emails) · Personal Voice | none |
| SEO audit | none beyond install | none | Marketing Skills (`seo-audit`, `ai-seo`, `programmatic-seo`) | none |
| Growth / CRO | none beyond install | none | Marketing Skills (`cro`, `ad-creative`, `marketing-psychology`, `pricing`) | none |
| Finance model | none beyond install | none | `dcf-model`, `3-statement-model`, `lbo-model`, `comps-analysis`, `pitch-deck` | none |
| Legal review | none beyond install | none | `contract-review`, `nda-triage`, `legal-risk-assessment`, `privacy-compliance` · `docx` | none |
| Ops / SOP / incident | none beyond install | none | `sop-builder`, `incident-postmortem`, `business-case`, `launch-runbook`, `internal-comms`, `xlsx` | none |
| Video | none beyond install | none | OpenMontage or Hyperframes | Cap (screen recording) |
| Deck / PPT | none beyond install | none | PPT Master or `pitch-deck` | none |
| Diagram / architecture doc | none beyond install | none | Diagram Design or archify | Excalidraw |
| Research (web / social) | none beyond install | research_web=agent-reach · research_social=last-30-days | none | none |
| Job search | none beyond install | none | Career-Ops | none |
| Data pull / SQL | none beyond install | none | `sql-queries` (`phuryn/pm-skills`) | none |
| Self-host stack setup | none beyond install | none | none | §7 |
| Post-launch | none beyond install | none | §13 | none |

Inline standards apply on top of every row, whatever is installed: code tasks use §8, §9, §10, §11 and §12; prose tasks use §12 and §17; launches use §13.

Unrouted inventory `[ ]`: these names appear in the source repo list but have no row. Use one only when the user names it: `addyosmani` Agent Skills, `h4ckf0r0day/obscura` (browser), `oso95/scroll-world`, `jakubkrehel/skills`, `google-labs-code/stitch-skills`, `zarazhangrui/frontend-slides`, `JCodesMore/ai-website-cloner-template`, `D4Vinci/Scrapling` (web extraction library), `awarexone/AXguard`, `npx modern-web-guidance@latest install` (modern HTML/CSS/JS guidance; the checklist says run it first for web work), `npx chrome-devtools-mcp@latest`, `travisvn/awesome-claude-skills` (directory: `playwright-skill`, `shadcn/ui`, `web-asset-generator`).

---

## §6 Tier 2: situational skills

Name the task before invoking `[H]`. Install only when a §5 row calls for it `[M]`.

### Marketing (12), from `coreyhaines31/marketingskills`

Install all: `npx skills add coreyhaines31/marketingskills`. Pick: `npx skills add coreyhaines31/marketingskills --skill page-cro copywriting seo-audit`. Plugin: `/plugin marketplace add coreyhaines31/marketingskills` then `/plugin install marketing-skills`.

| Skill | What | When | Replaces |
|---|---|---|---|
| `seo-audit` | On-page SEO: technical, content, titles, local, AI search | Before and after every launch | Manual SEMrush/Ahrefs audits |
| `programmatic-seo` | Pages at scale from data: templates, URL systems, quality gates | City × service pages | Hand-built page factories |
| `ai-seo` | Rank inside AI answers (AEO, GEO, LLMO, AI Overviews) | New content strategy | Guesswork |
| `cro` | Lift page and form conversion | Low conversion rates | A/B test guessing |
| `ad-creative` | Headlines, primary text, static ad batches | Paid acquisition | Manual ad variants |
| `marketing-psychology` | Mental models, biases, persuasion, pricing psychology | Pricing pages, offers | Generic "make it persuasive" |
| `social` | Posts for LinkedIn, X, Instagram, TikTok, Facebook | Content calendar | Manual posting |
| `copywriting` | Homepage, landing, pricing, feature copy | Any page rewrite | Blank-page copywriting |
| `content-strategy` | Pillars, clusters, editorial calendar | Content planning | Spreadsheet chaos |
| `video` | Scripts and produces video (AI tools, code, screen recording, avatars) | Video content | Manual scripting |
| `emails` | Welcome, onboarding, nurture, winback flows | Lifecycle email | Klaviyo templates |
| `pricing` | Tiers, value metrics, annual/monthly, price increases | Monetization | Gut-feel pricing |

Add-on: `pillar-content-architecture` (hub-and-cluster authority) via `npx skills add rampstackco/claude-skills`.

### Finance (5), from `anthropics/financial-services-plugins`

| Skill | What | When | Install |
|---|---|---|---|
| `dcf-model` | DCF valuation: WACC, terminal value, sensitivity | Valuing a company | `/plugin install dcf-model` |
| `3-statement-model` | Income statement, balance sheet, cash flow | Full financial model | `/plugin install 3-statement-model` |
| `lbo-model` | Sources and uses, debt schedules, IRR/MOIC | PE or buyout analysis | `/plugin install lbo-model` |
| `comps-analysis` | Peer benchmarking, valuation multiples, statistics | Relative valuation | `/plugin install comps-analysis` |
| `pitch-deck` | Populates IB PowerPoint templates from Excel, CSV, PDF | Investor decks | `/plugin install pitch-deck` |

Replaces manual Excel modeling. For SaaS monetization use `pricing` (Marketing).

### Operations (6)

| Skill | What | When | Install (repo → path) |
|---|---|---|---|
| `sop-builder` | SOPs with decision points and escalation | Documenting a process | `mfwarren/entrepreneur-claude-skills` → `skills/operations/sop-builder` |
| `incident-postmortem` | Blameless postmortems: verified timeline, root cause, owned actions | After every incident | `workspace-templates/ai-agent-templates` → `templates/skills/incident-postmortem` |
| `business-case` | ROI cases: Conservative/Base/Aggressive, TCO, NPV | Justifying spend | `yohayetsion/product-org-os` → `skills/business-case` |
| `launch-runbook` | Pre-launch checks, DNS cutover, rollback | Every go-live | `rampstackco/claude-skills` → `skills/launch-runbook` |
| `internal-comms` | 3P updates, newsletters, incident reports | Status communication | `anthropics/skills` → `skills/internal-comms` |
| `xlsx` | Excel with live formulas, zero formula errors | Financial and ops spreadsheets | `anthropics/skills` → `skills/xlsx` |

### Legal (6)

| Skill | What | When | Install |
|---|---|---|---|
| `contract-review` | Clause-by-clause review, risk scoring, prioritized redlines, missing-clause detection | Vendor or MSA review | `borghei/Claude-Skills` → `legal/contract-review` |
| `nda-triage` | GREEN/YELLOW/RED classification, 10-point screening checklist | High-volume NDAs | `legal/nda-triage` |
| `legal-risk-assessment` | 5×5 severity × likelihood matrix, risk register, escalation triggers | Deal risk review | `legal/legal-risk-assessment` |
| `privacy-compliance` | GDPR, CCPA, LGPD, POPIA, PIPEDA, PDPA, Privacy Act AU, PIPL, UK GDPR | Privacy policy, DPA | `legal/privacy-compliance` |
| `docx` (Anthropic) | Word docs with tracked changes (`<w:ins>`/`<w:del>`) | Redlining | `anthropics/skills` → `skills/docx` |
| `sql-queries` | Natural language to BigQuery, PostgreSQL, MySQL | Ad-hoc data pulls | `phuryn/pm-skills` → `pm-data-analytics/skills/sql-queries` |

Alternative: Anthropic `claude-for-legal` (skill names differ: `review`, `nda-review`, `reg-gap-analysis`). Policy pages are drafts until a qualified lawyer reviews them (§13).

### Security (2)

| Skill | What | When | Install |
|---|---|---|---|
| Claude-Red (`SnailSploit/claude-red`) | 78 offensive-security skills across 23 categories | Authorized red-team engagements, bug bounty triage, CTF prep, operator training only | `git clone https://github.com/SnailSploit/claude-red ~/.claude/skills/claude-red`; sparse: `git clone --filter=blob:none --sparse https://github.com/SnailSploit/claude-red && cd claude-red && git sparse-checkout set Skills/web Skills/active-directory` |
| security-audit-skill (`cloudflare/security-audit-skill`) | Multi-phase defensive audits with verified findings | Before launch; after a dependency update | `npx skills add cloudflare/security-audit-skill` |

Written authorization is required before any Claude-Red use `[H]`.

### Video and writing (7)

| Skill | What | When | Install |
|---|---|---|---|
| OpenMontage (`OpenMontageInc/OpenMontage`) | Agentic video production: 12 pipelines, 100+ tools, 700+ knowledge files | End-to-end video from a coding assistant | Python 3.10+, Node 22/24/26 (patched), FFmpeg; `git clone https://github.com/OpenMontageInc/OpenMontage.git && cd OpenMontage && make setup` |
| Hyperframes (`heygen-com/hyperframes`) | Each scene as HTML; renders deterministic MP4 | Code-driven video | See the repo README |
| Humanizer (`blader/humanizer`) | Detects and rewrites 29 AI writing patterns from Wikipedia's guide | Text that must sound human (never with Anti-AI, C5) | `npx skills add blader/humanizer` |
| ADHD (`ayghri/i-have-adhd`) | Shorter answers, one idea at a time; about 50% token savings | Concise, scannable output | `npx skills add ayghri/i-have-adhd` |
| PPT Master (`hugohe3/ppt-master`) | PDF, DOCX, URL, Markdown or text into editable .pptx | Deck from source material | `npx skills add hugohe3/ppt-master` |
| Diagram Design (`cathrynlavery/diagram-design`) | Explanations or draw.io/Mermaid sketches into editorial PNG/SVG diagrams | Architecture diagrams without the Mermaid look | `npx skills add cathrynlavery/diagram-design` |
| archify (`tt-a1i/archify`) | Ideas, plans or codebases into interactive HTML diagrams | Interactive architecture docs | `npx skills add tt-a1i/archify` |

### Research (7)

| Skill | What | When | Install |
|---|---|---|---|
| Graphify | See §3.1 | Structure map | `uv tool install graphifyy` |
| Agent Reach | See §3.1 | Live external sources | §3.1 |
| Understand | See §3.1 | Mental model | `npx skills add Egonex-AI/Understand-Anything` |
| Last 30 Days | See §3.1 | Trends | `npx skills add mvanhorn/last30days-skill` |
| Career-Ops (`career-ops-hq/career-ops`) | Scans job boards, scores jobs 1 to 5 against your CV, tailors ATS resume and cover letter, interview prep, tracking | Active job search | See the repo README |
| Anything (`justjavac/anything-skill`) | Matches "use anything to do X" to one of 62 `xxx-anything` skills and installs it | Only when the user asks for it; §0 rule 5 forbids skill discovery outside this file | `npx skills add justjavac/anything-skill` |
| REA (`morluto/rea`) | Binaries, APKs, Electron, firmware, web runtimes into MCP + CLI for evidence-backed reverse engineering | Authorized security research, malware analysis, legacy integration | See the repo README |

Security tools named by the checklist (find each official repo by name; install only what fits the stack, and write one line for each one skipped) `[H]`: gitleaks (secret scan over full git history), security-review, chrome-devtools-mcp, better-auth, tweakcn, claude-code-action, coolify, trivy (dependency, container, IaC scan), umami, ccusage, mem0, OpenSpec, semgrep (static analysis), zaproxy (dynamic scan of the running app), drizzle-orm, react-bits, claude-squad, marketingskills, OWASP CheatSheetSeries (follow for auth, sessions, XSS), claude-task-master.

---

## §7 Tier 3: self-hosted SaaS replacements

| Category | Tool | Replaces | Cloud option | Self-host option | Decision trigger |
|---|---|---|---|---|---|
| Database UI | NocoDB (`nocodb/nocodb`) | Airtable | Yes, paid tiers | Docker: `docker run nocodb/nocodb` | Self-host unless team under 3 and speed wins |
| Forms | Formbricks (`formbricks/formbricks`) | Qualtrics | Yes | Docker | Self-host for PII; cloud for a quick launch |
| Analytics | Umami (`umami-software/umami`) | Google Analytics | Yes | Docker | Self-host always (cookie-free, tiny) |
| CRM | Twenty (`twentyhq/twenty`) | Salesforce | Yes | Docker | Self-host above 10 users; cloud below 10 |
| Support | Chatwoot (`chatwoot/chatwoot`) | Intercom / Zendesk | Yes | Docker | Self-host for PII; cloud under 5 agents |
| E-signature | Documenso (`documenso/documenso`) | DocuSign | Yes | Docker | Self-host if legal data matters |
| Invoicing | InvoiceNinja (`invoiceninja/invoiceninja`) | Paid invoicing apps | Yes | Docker | Cloud under 20 invoices a month; self-host above |
| PDF | Stirling-PDF (`Stirling-Tools/Stirling-PDF`) | Adobe Acrobat | No | Docker or desktop | Self-host always |
| Documents | Paperless-ngx (`paperless-ngx/paperless-ngx`) | Paper files | No | Self-host | Self-host always |
| Social scheduling | Postiz (`gitroomhq/postiz-app`) | Buffer | Yes | Self-host | Cloud under 5 accounts |
| Newsletters | Listmonk (`knadh/listmonk`) | Mailchimp | No | Single binary | Self-host always |
| Publishing | Ghost (`TryGhost/Ghost`) | Substack | Yes, paid | Self-host | Cloud under 1k subscribers; self-host above |
| Screen recording | Cap (`CapSoftware/Cap`) | Loom | Yes | Desktop app | Desktop always |
| Video calls | Jitsi Meet (`jitsi/jitsi-meet`) | Zoom | Public hosted instance | Docker | Public instance for internal; self-host for compliance |
| Whiteboard | Excalidraw (`excalidraw/excalidraw`) | Paid whiteboards | excalidraw.com | Self-host | Cloud for ad-hoc; self-host for a team |
| Passwords | KeePassXC (`keepassxreboot/keepassxc`) | 1Password | No | Desktop | Desktop always |
| Files | Nextcloud (`nextcloud/server`) | Google Drive | No | Docker | Self-host always for control |

Decision rule, applied in this order for every Tier 3 tool `[H]`:

1. Data sensitivity: PII, legal, financial or customer data → self-host.
2. Team size: under 3 users and under 20 objects a month → cloud (unless step 1 applies).
3. Cost: SaaS above $50 a month → self-host.
4. Lock-in: proprietary format → self-host.
5. Default: self-host anything the team will use for more than 6 months.

Decide per tool when the need appears. Self-hosting every tool on day one is an anti-pattern (§16). Self-hosting is a liability without backup, restore and upgrade scripts (§8 backups apply). Licence note: C19.

Log every decision in `.agent/stack.lock.md` `[M]`:

```
tool: nocodb
decision: self-host
reason: PII + >6 months
deploy: docker compose -f nocodb/docker-compose.yml
```

---

## §8 Architecture standard

Full standard with every rule: `reference/architecture.md`. Load it when designing modules, events, jobs, webhooks, retries, health checks, backups or releases. The core rules:

| Rule | Tag |
|---|---|
| Modular monolith is the default: one application, separated business modules with defined responsibilities and controlled communication. Do not create empty modules to fill a template. | `[H]` |
| Microservices only with a proven need: independent deployment, independent scaling, separate team ownership, different infrastructure, or strong isolation of critical workloads. Never split a working monolith because microservices are popular. | `[H]` |
| Sync calls when an immediate response is required (auth, profile updates, availability, payment validation, dashboards). Events when work can happen later (user registered, payment completed, email requested). | `[H]` |
| Outbox: when a database change must reliably trigger async work, commit the business change and the outbox record in one transaction. Events are durable, identifiable and safe to process more than once. | `[H]` |
| Strong consistency for payments, inventory, booking capacity, financial records, account balances. Eventual consistency for analytics, search indexing, notification delivery, reporting. | `[H]` |
| CQRS only when read and write loads differ a lot, reporting hurts normal traffic, or read models need separate tuning. No separate databases without a measured benefit. | `[H]` |
| Saga for workflows across independent systems, with completion state, failure states, retry policy, compensation actions and a manual recovery procedure. No distributed 2PC. | `[H]` |
| Idempotency on payments, bookings, webhooks, notifications, orders, subscription changes, jobs. Stable keys (`payment:{orderId}`) plus database uniqueness. A repeat returns the original result. | `[M]` unique constraint exists |
| Retries: only retryable failures (network, timeout, provider outage, 429, 5xx). Bounded, exponential backoff with jitter, then dead letter. Never retry forever. | `[M]` grep for unbounded loops around remote calls |
| Circuit breaker (CLOSED, OPEN, HALF-OPEN) on email, payment, video, SMS and external APIs. Validation errors do not count as outages. | `[H]` |
| Every external request has a timeout. A timeout never leaves a business operation inconsistent. | `[M]` grep fetch/HTTP clients for a timeout option |
| Avoid premature complexity. Incremental improvements over big-bang rewrites. Not every project needs every pattern. | `[ ]` |

---

## §9 Database engineering standard

Full standard (16 phases, 16 principles): `reference/database.md`. Load it before touching a schema, index, query, migration, cache or pool. The core rules:

1. `[H]` Audit first. Before changing anything, inspect schema, relationships, indexes, constraints, migrations, queries, N+1 patterns, pool config, caching, jobs, transactions, backups. Never assume the database from the framework.
2. `[H]` Evidence before change. Use execution plans (`EXPLAIN ANALYZE`, `explain("executionStats")`, Query Store), query logs and statistics. Never invent a performance problem without evidence.
3. `[H]` Schema: right types and sizes; PK and FK; unique only for truly unique data; NOT NULL and CHECK where they apply; correct 1:1, 1:n, n:m relationships; explicit delete and update behaviour. Normalize by default. Denormalize only with proof from read patterns.
4. `[M]` Indexing from real query patterns: every frequent WHERE, JOIN, ORDER BY, GROUP BY, DISTINCT, search, FK. No duplicate or redundant indexes. Composite order: equality, then range, then sort. Create indexes concurrently or online in production. Never drop an index only because it looked unused for a short time.
5. `[M]` Queries: no N+1, no `SELECT *`, no unbounded result sets, no repeated identical queries per request, parameterized always. Paginate: offset for small sets, cursor/keyset for large or changing sets, stable order with a unique tie-breaker, enforced page-size limit.
6. `[H]` Pool connections. Total pool size across app instances, workers and services stays under the database's safe limit. Acquisition timeout, query timeout, idle management, backpressure. No connection per query.
7. `[H]` Transactions: correct boundaries, atomic updates, optimistic concurrency or row locks, consistent lock ordering. No long transactions, no locks held during external API calls, no unprotected read-modify-write. Database uniqueness, not only app checks, stops duplicates. Integrity beats speed for money, inventory, exams, results.
8. `[H]` Caching only with measured benefit: cache-aside (or justified pattern), explicit TTL, key naming, invalidation on writes, stampede prevention, bounded memory, cache-down behaviour, cache hit/miss ratio tracked. Cache never bypasses auth or tenant isolation. Redis is never the source of truth unless the design says so.
9. `[H]` Baseline: measure p50/p95/p99, slowest and most frequent queries, CPU, memory, connections, cache hit ratio before and after. When measurement is unavailable, document the limit. Never fabricate a baseline or claim an improvement without numbers.
10. `[H]` Deliverable: an audit report with existing architecture, bottlenecks, severity, evidence and recommended changes. No destructive change before the audit is complete.
11. `[H]` Existing projects: keep the engine, ORM and API contracts; versioned, backward-compatible, additive-first migrations; never reset, truncate or recreate production; never generate fake production data. Data loss, downtime or incompatibility risk → stop and get approval.
12. `[H]` A backup is not reliable until a restore has been tested.

---

## §10 State and transition contract

Full contract, worked examples and the UI checklists: `reference/state-choreography.md`. Load it before writing any component.

The states (12 baseline plus optimistic, C2): `default`, `hover`, `focus-visible`, `active`, `disabled`, `loading`, `skeleton`, `empty`, `error`, `success`, `offline`, `reduced-motion`, `optimistic`.

Required states per component `[M]` (checked by `slop-check/check-ui-states.sh`):

| Component | Required states |
|---|---|
| button | default, hover, focus-visible, active, disabled, loading |
| input / field / select / textarea | default, hover, focus-visible, error, disabled, loading |
| card | hover, loading, skeleton, error, empty |
| list / table / grid | default (filled), hover, loading, skeleton, empty, error |
| modal / dialog / drawer | open, closed, focus-trap, focus-restore, close-on-esc |
| toast / alert / banner | success, error, info, dismiss, live region |
| nav / menu | hover, focus-visible, active (`aria-current`) |
| form | default, validation error, submit loading, success, server error, disabled |
| media / image / video | loading, loaded, error |
| empty view | empty, plus its action's button states |
| anything animated | reduced-motion |
| app level | offline handling; optimistic updates roll back on failure |

Transition spec `[H]`: every state pair the component can move between gets one row before code.

```
from → to | trigger | duration | easing | property | fallback
```

Motion safety: transform and opacity only (C13); `prefers-reduced-motion` handling is mandatory, as a designed still with instant changes (C14); no layout-thrashing properties (width, height, top, left, margin); 60fps budget, hard fail above p95 20ms desktop or 25ms mobile at 4× throttle (C15); `will-change` only during the animation.

Focus: trap focus in modals; restore focus on close; visible ring on every focusable element (never `outline: none` without a replacement); roving tabindex in lists and menus.

Async: ARIA live region announces loading → success or error; optimistic UI ships with rollback; the skeleton matches final dimensions so loading → loaded shifts nothing (CLS).

Run the 20-point rubric in `reference/state-choreography.md` on your own output before handing back `[H]`.

---

## §11 Master checklists

Each item is marked PASS (with evidence), FAIL (fix, then re-verify) or N/A (with a reason). Never PASS without proof: file path, test, command output or screenshot `[H]`. Fill-in forms with the check command for every `[M]` item: `checklists/copy.md`, `checklists/seo.md`, `checklists/performance.md`, `checklists/security.md`. Items the source tagged `[M]` that no script can decide were moved to `[H]`; the reason sits next to each one in the checklist file.

### Copy (20)

1. `[M]` No em dashes in body text
2. `[M]` No two-beat antithesis (`not just X, but Y`)
3. `[M]` No aphorism formulas (`It's not X, it's Y`)
4. `[H]` Specific headlines, not generic
5. `[H]` Benefit before feature
6. `[H]` Sell above the fold
7. `[H]` Break up blocks of text
8. `[H]` Punchy, not padded
9. `[H]` Keep copy scannable
10. `[H]` Body supports the headline
11. `[H]` Cut generic openers ("In today's world...")
12. `[H]` Remove unnecessary info
13. `[H]` Objections before the CTA
14. `[H]` 1 to 3 key points per section
15. `[H]` Cut fabricated claims
16. `[H]` CTAs: clear verb plus outcome
17. `[H]` Talk to one buyer
18. `[H]` One idea per section
19. `[H]` Proof next to the claim
20. `[H]` Write for lazy people (skim-level readability)

### SEO (20)

1. `[M]` sitemap.xml exists, lists every public route
2. `[M]` robots.txt exists, no accidental `Disallow: /`
3. `[M]` No noindex on public pages
4. `[M]` Canonical on every route (404/500/error exempt)
5. `[M]` Meta title unique, max 60 chars
6. `[M]` Meta description unique, max 160 chars
7. `[M]` Exactly one h1 per page
8. `[M]` Heading order has no skipped levels
9. `[M]` Alt text on every meaningful image, `alt=""` for decorative
10. `[M]` Schema markup (JSON-LD) on every page type the plan marks eligible
11. `[M]` At least 3 internal links per page
12. `[M]` Zero broken links
13. `[M]` Images compressed: WebP or AVIF, responsive sizes
14. `[M]` Core Web Vitals: LCP max 2.5s, INP max 200ms, CLS max 0.1
15. `[M]` Mobile layout at 375w, no overflow
16. `[M]` HTTPS enforced, no mixed content
17. `[M]` URL slugs: lowercase, hyphens, no IDs, no params
18. `[M]` og:image present, 1200×630
19. `[H]` Search Console verified, sitemap submitted
20. `[M]` llms.txt current with version and latest report

### Performance (20)

1. `[M]` Images compressed, AVIF/WebP with fallback
2. `[M]` Below-fold images use `loading="lazy"`
3. `[M]` LCP image is not lazy-loaded
4. `[M]` Code-split, no single chunk over the declared budget
5. `[M]` API responses cached (Cache-Control on cacheable GETs)
6. `[H]` CDN fronts static assets
7. `[M]` JS and CSS minified
8. `[H]` No extra re-renders (source `[M]`; needs profiler judgement)
9. `[H]` Input handlers debounced (source `[M]`; no reliable grep)
10. `[H]` Large lists paginated or virtualized
11. `[M]` Unused packages removed
12. `[M]` Non-critical scripts deferred
13. `[M]` Loading skeletons for async content
14. `[H]` Load balancer when traffic justifies
15. `[H]` API payloads trimmed to what the client uses
16. `[H]` DB connections pooled
17. `[H]` Costly query results cached
18. `[H]` N+1 queries fixed
19. `[H]` Server-side caching on expensive routes
20. `[H]` Lighthouse run recorded with real numbers

### Security (20)

1. `[M]` Admin routes require auth, noindex set
2. `[H]` Server-side permissions on every access check
3. `[M]` Row-level security where applicable
4. `[H]` Email verification on signup
5. `[H]` Passwords hashed with bcrypt or argon2
6. `[M]` No auth tokens in localStorage (cookies: httpOnly, Secure, SameSite)
7. `[M]` No secrets in client bundles
8. `[M]` .env not in git
9. `[M]` No sensitive data in logs
10. `[H]` All SQL parameterized
11. `[M]` Form inputs validated server-side (schema parse in every mutation handler)
12. `[M]` Output escaped, no raw innerHTML with user input
13. `[M]` File uploads validated by MIME and size
14. `[H]` Webhook signatures verified
15. `[M]` Rate limits on auth, contact, mutations
16. `[M]` CORS narrow, no wildcard in production
17. `[M]` Production debugging off
18. `[H]` Vulnerable dependencies updated
19. `[H]` Security scan run, results recorded
20. `[H]` No client-supplied value trusted for authorisation (source `[M]`; needs data-flow review)

The other masterCheckList sections are part of this skill too. Privacy and Compliance (20), Stack (3) and the security lists (SECURITYMAXXING 18, "don't get hacked" 20, before launch 20, attack audit 20, legal 20) live in `checklists/security.md`. Accessibility (12), Motion and Restraint (10), Typography (6), Completeness (7), User flow (6), Micro-states (5), Media (7), Design defaults (17), the 20 UI tips, the design vocabulary and the gate axes live in `reference/state-choreography.md`.

---

## §12 Anti-slop gates

A deliverable that fails any gate is not returned `[M]`. Run `bash scripts/slop-check.sh --keep-going` from the project root, with this skill's `slop-check/` folder copied or linked there.

| Gate | File | Fails when |
|---|---|---|
| Prose | `slop-check/check-prose.py` | Any banned word (max 0 hits); em dash above 8 per 1000 words in docs, above 0 in site copy (`--copy`); any banned pattern |
| Code | `slop-check/eslint-slop.config.mjs` | Unused vars, unreachable code, empty blocks, `console.log` (warn/error allowed), `debugger`, `alert`, `any`, non-null `!`, duplicate keys/args/imports, self-compare, `eval`, implied eval, `new Function`, `javascript:` URLs, TODO/FIXME/XXX/HACK |
| Commented code | `slop-check/check-commented-code.sh` | 3 or more consecutive commented lines that look like code |
| UI states | `slop-check/check-ui-states.sh` | A component file misses a §10 required state, without a `slop-ignore-states: <states> -- <reason>` comment |
| Runtime (optional) | `slop-check/playwright-states.spec.ts` | Button cannot reach hover, focus-visible, disabled; form shows no loading/success/error; skeleton → loaded shifts 8px or more; transitions not 0s under reduced motion |
| Runner | `scripts/slop-check.sh` | Any gate above fails |
| Stack | `scripts/verify-stack.sh` | Lock file missing or a slot empty; two picks in a slot; a §4 pair locked together; unhealthy Docker service |

Banned words (the full list in `slop-check/banned-words.txt`; the file is the source of truth):

```
delve unlock leverage harness showcase foster underscore navigate unleash elevate
streamline supercharge revolutionize demystify empower utilize facilitate endeavor commence
robust vibrant pivotal intricate crucial essential paramount seamless cutting-edge innovative
revolutionary unprecedented transformative game-changing bespoke curated immersive holistic
groundbreaking next-generation world-class best-in-class
tapestry landscape realm journey paradigm synergy fabric bedrock cornerstone beacon testament
ecosystem stakeholder
furthermore moreover additionally consequently notwithstanding nevertheless
```

Banned patterns (`LABEL ||| REGEX`, case-insensitive, from `slop-check/banned-patterns.txt`):

```
Em-dash overuse              ||| —.*—.*—
Rule of three (adjective)    ||| \b\w+,\s+\w+,\s+and\s+\w+\b
Bold bullet title            ||| ^\*\*[^*]+\*\*\s*[—:-]
Openers: today's world       ||| [Ii]n today'?s\s+(fast[- ]paced|digital|modern|ever[- ]evolving)
Openers: world where         ||| [Ii]n a\s+(world|time|era)\s+where
Openers: ever-evolving       ||| ever[- ](evolving|changing|growing)
Not just X, it's Y           ||| not\s+just\s+\w+[\s\S]{0,40}it'?s\s+\w+
Two-beat antithesis          ||| not\s+just\s+[^.\n]{1,40}\bbut\b
Aphorism formula             ||| it'?s\s+not\s+[^.\n]{1,40},\s*it'?s\b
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

Code gates from the router contract that no linter decides `[H]`: no copy-pasted blocks over 10 lines; tests exist for the happy path and at least one failure path.

Design gates `[H]`: one aesthetic direction declared (not three); palette chosen, not defaulted; type scale defined, not defaulted; motion budget declared (durations, easing); contrast passes WCAG AA (`[M]` via axe or Lighthouse).

Wiring `[M]`: `.pre-commit-config.yaml` runs `scripts/slop-check.sh` and `scripts/verify-stack.sh` on every commit (`pip install pre-commit && pre-commit install`); `.github/workflows/slop-check.yml` runs the same gates on every PR and push to main. Both templates are in `README.md`.

---

## §13 Pre-launch checklist

Run before launch and again after every deploy (C16). Fix Core Web Vitals before scaling traffic.

1. `[M]` robots.txt: `User-agent: *` / `Allow: /`; validate it.
2. `[M]` sitemap.xml with production URLs.
3. `[H]` Google Search Console: verify, submit the sitemap, watch coverage; monitor 404s daily.
4. `[H]` Bing Webmaster Tools: install and submit.
5. `[H]` Microsoft Clarity: install for session recordings and heatmaps.
6. `[H]` Google Business Profile: create or claim, link services.
7. `[M]` One landing page per service (and a 24/7 service page if the business offers 24/7). Path per C18.
8. `[M]` Title pattern `<Service> in <Serving Area>`.
9. `[H]` Profiles and reviews everywhere: Google, Yelp, Trustpilot, Facebook.
10. `[M]` PageSpeed Insights: pass Core Web Vitals (LCP max 2.5s, INP max 200ms, CLS max 0.1).
11. `[H]` Redirects: for the first two weeks, fix missing redirects as they appear.
12. `[H]` Policy pages match what the app does, marked "DRAFT: review by a qualified lawyer before launch" in `MANUAL_TESTS.md`.

---

## §14 Enforcement rules

Every MUST is a gate. Every NEVER is a hard stop.

MUST:

- `[M]` Install Tier 0 before any other action, or log the skip and use the §2 fallback.
- `[M]` Declare Tier 1 picks in `.agent/stack.lock.md`.
- `[M]` Use the §5 routing table for every task, and state which row the task mapped to.
- `[M]` Run §12 before returning any deliverable.
- `[M]` Log paid vs self-host for every Tier 3 tool.
- `[H]` Refuse, and ask, when a task has no routing row.
- `[H]` Present audit and plan, then implement only after approval (C8).
- `[H]` Give every checklist item PASS with evidence, FAIL then fix, or N/A with a reason.
- `[M]` Keep `HANDOVER.md` current: done, in progress, next, known issues, how to resume.
- `[M]` Put only what you truly cannot test (real devices, real third-party accounts, real payments) in `MANUAL_TESTS.md`, with exact steps. Everything else you test yourself.
- `[M]` Run lint, typecheck, build and unit tests locally before pushing to CI.
- `[M]` Commit after every completed job with a proper message and short summary.

NEVER:

- `[M]` Install two Tier 1 skills in the same slot.
- `[M]` Combine two skills from §4.
- `[H]` Invoke a Tier 2 skill without naming the task it serves.
- `[M]` Invent a skill or repo name.
- `[H]` Search the web for "best skill for X".
- `[M]` Ship a deliverable that fails §12.
- `[M]` Skip Tier 0 because "it's a small task."
- `[H]` Run a destructive, risky or costly change, a database migration that risks data loss or downtime, or a major architecture decision without approval.
- `[H]` Fabricate benchmarks, test results, reviews, testimonials or claims.
- `[H]` Add paid or trial-only dependencies without approval.
- `[H]` Weaken access control for performance.
- `[M]` Push untested work anywhere but a feature branch marked "not tested" (C9).
- `[H]` Retrigger CI blindly. Read the logs, fix the root cause, then rerun. Cancel superseded runs (`concurrency` with `cancel-in-progress`); cache dependencies and builds; use path filters; run CI on whole feature groups.
- `[H]` Call work done while it is partial or "mostly complete."

Hard stops: stop and ask the user when a task has no row; a change risks data loss, downtime or incompatibility; a decision is destructive, costly or a major architecture choice; a required source, credential or dataset is missing and the gap would force you to pretend.

---

## §15 Execution flow (every task, any agent)

Agent-agnostic rule: if the current host cannot install a skill in the row, skip it, write one line to `.agent/install.log` (skill, host, reason), apply this skill's inline standard for that area, and continue. Never fail the task for a missing optional skill.

1. Read the task.
2. Audit before proposing: framework, database, hosting, integrations, auth, deploy flow, existing solutions to keep. Map real gaps; never assume missing features.
3. Match the task to a §5 row. No match → stop, ask the user.
4. Read `.agent/stack.lock.md`. Fill any empty required slot with one skill and log it.
5. Check §4 for the combination. Resolve any conflict per §4 and log the resolution.
6. Install Tier 0 and the row's Tier 2 skills where the host supports them; otherwise apply the rule above.
7. Plan the smallest safe implementation: for UI, the §10 state inventory and transition rows; for data, the §9 audit and index plan; for services, the §8 failure design; Tier 3 decisions per §7. Classify findings by criticality and business impact.
8. Approval gate: present the audit and the plan. Wait for explicit approval. No code before it.
9. Execute one feature group at a time in focused, reviewable changes. Read the group's code line by line, map every action and side effect, hunt bugs (security, logic, races, bad input, empty and error states). Write the tests, run them red before the fix and green after.
10. Run §12 (`scripts/slop-check.sh --keep-going`) and every applicable §11 checklist with evidence.
11. If any gate fails: fix, then rerun step 10. Repeat until all pass.
12. Return the deliverable plus the log: routing row, Tier 1 picks, Tier 2 used, Tier 3 decisions, install skips, gate results, tests not performed, remaining gaps. Update `HANDOVER.md` and `MANUAL_TESTS.md`.

### §15.1 First-run proof (once per new setup)

Nothing counts as working until it has run end to end. On a new machine or a new project, prove the stack before the first real task `[M]`:

1. Fresh folder, empty git repo.
2. Install Tier 0 and the Tier 1 picks per step 6; confirm the host was detected and skips are logged in `.agent/install.log`.
3. `bash scripts/verify-stack.sh` exits 0.
4. Drop in the `AGENTS.md` / `CLAUDE.md` trigger from this skill's `README.md`.
5. Build a tiny app (a todo app is enough) through the §5 row; confirm the lock file picks.
6. Every component hits the §10 matrix (button, input, list, modal, toast).
7. `bash scripts/slop-check.sh --keep-going` passes, or the failures are caught and fixed.
8. Start every Tier 3 service the project uses; each comes up healthy.
9. Run §13.
10. Write `DEMO_REPORT.md`: what worked, what broke, what was patched. A bug found in any skill file gets fixed in that file, then the run repeats.

Definition of done `[M]`: lint, typecheck, build and all tests pass locally and in CI; gitleaks, trivy, semgrep and zaproxy runs are clean or each finding is fixed or justified; no console errors, dead code, TODOs, placeholder text or secrets in the repo; README, `.env.example`, `SECURITY_AUDIT.md` (all checklists with evidence), `HANDOVER.md` and `MANUAL_TESTS.md` complete.

---

## §16 Anti-patterns

Each entry is a known failure. The fix is the rule in the section named.

| # | Anti-pattern | Fix | Where |
|---|---|---|---|
| 1 | Spinner-only loading | Skeleton that matches final layout | §10 |
| 2 | Error shown with `alert()` | Inline error state plus live region | §10, §12 ESLint `no-alert` |
| 3 | Hover-only affordances | Same affordance on focus-visible and touch | §10 |
| 4 | Disabled without a reason | State the reason next to the control | §10 |
| 5 | Transition on height or width | Transform and opacity only | §10 |
| 6 | Purple gradient as default | Palette chosen from the brief | §12 design gates |
| 7 | Emoji as UI labels or icons | Real icons (Lucide, Heroicons) | §12 design gates |
| 8 | Stock AI look: glows, sparkles, default glassmorphism | One declared aesthetic direction | §12 design gates |
| 9 | Distributed monolith | Modular monolith until need is proven | §8 |
| 10 | Distributed 2PC | Saga with compensation | §8 |
| 11 | Infinite retries | Bounded backoff with jitter, then dead letter | §8 |
| 12 | Sync chains pretending to be async | Events with outbox | §8 |
| 13 | One model for everything under very different read/write loads | Selective CQRS | §8 |
| 14 | N+1 queries | Batch, join, or eager load | §9 |
| 15 | Missing indexes on frequent filters and joins | Index from real query patterns | §9 |
| 16 | Inventing performance problems | Evidence from execution plans first | §9 |
| 17 | Indexing everything | Index strategically; count write cost | §9 |
| 18 | Redis as source of truth, or cache without invalidation | Cache-aside, TTL, invalidation on write | §9 |
| 19 | Locks held during external API calls | Commit first, call after, outbox for follow-up | §9 |
| 20 | In-memory jobs for important work | Persistent job storage with retries and dead letter | §8 |
| 21 | Frontend checks as the only security boundary | Server-side permission on every access | §11 Security |
| 22 | Auth tokens in localStorage | httpOnly, Secure, SameSite cookies | §11 Security |
| 23 | Price taken from the browser | Compute prices server-side | `checklists/security.md` attack audit |
| 24 | Backup never restored | Test a real restore | §9, §8 |
| 25 | Installing all 30+ packs at once | Tier 0 first, Tier 2 per routing row | §1 |
| 26 | Caveman and Humanizer on the same output | One per output | §4 |
| 27 | Hallmark and UI UX Pro Max at once without a direction | One aesthetic authority | §4 |
| 28 | Self-hosting every SaaS tool on day one | Per-tool decision rule | §7 |
| 29 | Skipping the launch checklist (sites stay invisible for weeks without GSC, sitemap, robots) | Run §13 before launch and after every deploy | §13 |
| 30 | Commented-out code, `console.log`, unjustified `any`, TODOs left in | Delete or justify | §12 |
| 31 | Happy-path-only UI: one state shipped, eleven improvised | Full state inventory before code | §10 |
| 32 | Lorem ipsum, stock hero layouts, identical card grids, generic gradients, emoji bullets | Real content, intentional palette, distinctive type pair | §17, §12 |
| 33 | Fabricated claims, reviews or benchmarks | Proof next to the claim, or cut it | §11 Copy, §9 |
| 34 | Rewriting a working app, adding a broker or microservices to satisfy a standard | Smallest safe change | §8 |
| 35 | Retriggering CI blindly | Read logs, fix root cause | §14 |

---

## §17 Humanized voice rules

Output reads like a senior engineer wrote it. These rules cover chat replies, docs, commits and page copy.

1. `[H]` Short sentences. Direct. No filler.
2. `[M]` Zero hits from the banned-word list in §12. The full list again, so this section stands alone:

```
delve unlock leverage harness showcase foster underscore navigate unleash elevate
streamline supercharge revolutionize demystify empower utilize facilitate endeavor commence
robust vibrant pivotal intricate crucial essential paramount seamless cutting-edge innovative
revolutionary unprecedented transformative game-changing bespoke curated immersive holistic
groundbreaking next-generation world-class best-in-class
tapestry landscape realm journey paradigm synergy fabric bedrock cornerstone beacon testament
ecosystem stakeholder
furthermore moreover additionally consequently notwithstanding nevertheless
```

3. `[M]` No `In today's world` or `In today's fast-paced world` openers; no `delve`, `unlock`, `leverage`; none of the §12 patterns.
4. `[H]` State why a rule exists in one line, then the rule.
5. `[H]` Give every rule a "when this bites you" example. Example: "Never retry forever. When this bites you: a provider outage turns one failed email into 40,000 queued sends."
6. `[H]` Tables over paragraphs where the data is tabular.
7. `[H]` No hype, no emoji headers, no `revolutionary`.
8. `[M]` No em dashes in page copy; at most 8 per 1000 words in docs (C1).
9. `[H]` Copy uses specific headlines, benefit before feature, proof next to the claim, one idea per section, CTAs as verb plus outcome (§11 Copy).
10. `[H]` Self-check every screen and paragraph: would a human designer or editor ship this?

---

## §18 File tree

```
production-grade-dev/   (installed by npx skills add; lives in skills/ in the repository)
  SKILL.md
  VERSION
  README.md            (project wiring: gates, hooks, CI, trigger)
  checklists/
    copy.md
    seo.md
    performance.md
    security.md
  slop-check/
    banned-words.txt
    banned-patterns.txt
    check-prose.py
    eslint-slop.config.mjs
    check-commented-code.sh
    check-ui-states.sh
    playwright-states.spec.ts
  scripts/
    slop-check.sh
    verify-stack.sh
  reference/
    architecture.md
    database.md
    state-choreography.md
```

Runtime files the agent creates in the project, outside this folder: `.agent/stack.lock.md`, `.agent/install.log`, `HANDOVER.md`, `MANUAL_TESTS.md`, `SECURITY_AUDIT.md`, `MEDIA.md`, `DEMO_REPORT.md`.
