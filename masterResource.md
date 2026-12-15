The Production-Grade Agent Stack — Master SKILL.md

Below is the consolidated, one-click-copy SKILL.md covering every repo, skill, plugin, and tool from this conversation — grouped by domain, with what it is, when to use it, how to install/invoke, what it replaces, and alternatives.

---

```markdown
---
name: production-agent-stack
description: >
  The complete production-grade agent stack: 30+ skill packs, MCP servers,
  design systems, marketing/finance/legal/ops skill libraries, self-hosted
  SaaS replacements, security suites, video pipelines, and prompt-engineering
  tooling. Use when building, shipping, or operating a full-stack product
  with AI coding agents (Claude Code, Cursor, Codex, Gemini CLI, OpenCode).
license: MIT
version: 1.0.0
---

# Production Agent Stack — Master Skill

## 0. How to use this skill

1. **Pick your agent host** — Claude Code, Cursor, Codex, Gemini CLI, or OpenCode.
2. **Install the core layer first** (§1) — Superpowers + Context7 + Claude-Mem.
3. **Install the domain packs you need** (§2–§10).
4. **Self-host the SaaS replacements** (§11) to own your data plane.
5. **Use the architecture patterns** (§12) as the design contract for your app.
6. **Run the post-launch checklist** (§13) after every deploy.

### Universal install patterns

| Host | Skill install | Plugin install | MCP install |
|---|---|---|---|
| Claude Code | `npx skills add <owner>/<repo>` | `/plugin marketplace add <owner>/<repo>` then `/plugin install <name>` | `claude mcp add <name> -- <command>` |
| Cursor | `npx skills add <owner>/<repo> -g` | — | `.cursor/mcp.json` |
| Codex | `npx skills add <owner>/<repo>` | — | `~/.codex/config.toml` |
| Gemini CLI | `gemini skills install <repo> --path <dir>` | — | `settings.json` |

> **Rule:** always prefer `npx skills add` over `git clone` — it handles symlinks, updates, and multi-host installs.

---

## 1. Core Agent Infrastructure

### 1.1 Superpowers — the planning + TDD backbone
- **What:** Full skill pack enforcing TDD, systematic debugging, design-first planning, and subagent-driven development automatically.
- **When:** Every non-trivial feature. Start here before any code.
- **Install:**
  ```bash
  /plugin marketplace add obra/superpowers-marketplace
  /plugin install superpowers@superpowers-marketplace
```

Verify with help me plan this feature.

· Replaces: ad-hoc “just write the code” prompting.
· Alternatives: BMAD Method (§1.4), GStack (§1.5).

1.2 Context7 — live, version-exact docs

· What: MCP server that pulls current library documentation by version.
· When: Any time you’re about to use an API you’re not 100% sure of.
· Install: claude mcp add context7 -- npx -y @upstash/context7-mcp
· Replaces: guessing from stale training data.
· Alternatives: WebFetch of official docs; mcp-builder to build your own doc server.

1.3 Claude-Mem — memory across sessions

· What: Compresses session activity into persistent memory, injects relevant context into future sessions. Works with Claude Code, Cursor, Codex, Gemini, Copilot, OpenCode.
· When: Long-running projects where you keep re-explaining context.
· Install:
  ```bash
  npx claude-mem install
  # or inside Claude Code:
  /plugin marketplace add thedotmack/claude-mem
  /plugin install claude-mem
  ```
· Replaces: manually re-pasting “here’s what we did last time.”
· Alternatives: GSD (§1.6), BMAD memory modules.

1.4 BMAD Method — full agile team as prompts

· What: “Breakthrough Method of Agile AI-Driven Development” — CEO, PM, Architect, Dev, QA as structured agent roles. v7 rebuilt on open Agent Skills format.
· When: Greenfield product builds, multi-week projects, teams that want ceremony.
· Install: npx bmad-method install (Node 22+), then bmad setup in your agent.
· Replaces: hand-rolled PRD → ticket → code workflows.
· Alternatives: GStack (§1.5), Superpowers (§1.1) for lighter-weight TDD.

1.5 GStack — Garry Tan’s Claude Code workflow

· What: 23 opinionated tools; agent plays CEO, Designer, Eng Manager, Release Manager, Doc Engineer, QA via slash commands (/office-hours, /review, /qa, /browse).
· When: Solo founder or small team wanting a structured shipping cadence.
· Install:
  ```bash
  git clone --single-branch --depth 1 https://github.com/garrytan/gstack.git ~/.claude/skills/gstack
  cd ~/.claude/skills/gstack && ./setup
  ```
  Then add a gstack section to CLAUDE.md.
· Replaces: freelancing project management.
· Alternatives: BMAD (§1.4).

1.6 GSD — lightweight spec-driven dev

· What: Meta-prompting + context engineering + spec-driven development; skips optional steps.
· When: You want Superpowers-style rigor without the full plugin weight.
· Install: npx skills add gsd-build/get-shit-done
· Replaces: heavyweight planning frameworks.
· Alternatives: Superpowers (§1.1).

1.7 Caveman — token compression

· What: Makes the agent “talk like a caveman” while preserving information; up to 87% token savings.
· When: Long sessions, cost-sensitive work, or when context is filling up.
· Install: npx skills add JuliusBrussee/caveman
· Replaces: manual “be concise” instructions.
· Alternatives: Headroom (§1.8).

1.8 Headroom — pre-LLM context compression

· What: Compresses tool outputs, logs, files, and RAG chunks before they hit the model; 20% savings for coding agents, 60–95% for JSON.
· When: Agent is drowning in verbose tool output.
· Install: npx skills add LIghtJUNction/headroom
· Replaces: “summarize this” prompts.
· Alternatives: Caveman (§1.7).

1.9 ECC — full Claude Code config system

· What: 68 agents, 286 skills, memory optimization, continuous learning, security scanning. Anthropic hackathon winner.
· When: You want a batteries-included Claude Code setup.
· Install: npx skills add affaan-m/ECC
· Replaces: assembling your own .claude/ from scratch.
· Alternatives: Superpowers + Claude-Mem + GSD combo.

1.10 Agent Skills (Anthropic official)

· What: Open Agent Skills format + official skills: docx, pdf, pptx, xlsx, frontend-design, mcp-builder, skill-creator, webapp-testing, internal-comms.
· When: Always — this is the baseline.
· Install:
  ```bash
  /plugin marketplace add anthropics/skills
  /plugin install document-skills@anthropic-agent-skills
  /plugin install example-skills@anthropic-agent-skills
  ```
  Or per-skill: npx skills add https://github.com/anthropics/skills --skill frontend-design
· Replaces: nothing — it is the standard.
· Alternatives: none.

1.11 Matt Pocock Skills

· What: Engineering + productivity skills: grill-me, write-a-skill, handoff, setup-matt-pocock-skills, TDD, bug diagnosis, domain modeling.
· When: You want rigorous engineering discipline in the agent.
· Install:
  ```bash
  npx skills@latest add mattpocock/skills
  # then run once per repo:
  /setup-matt-pocock-skills
  ```
  For VS Code: Chat: Install Plugin From Source → https://github.com/mattpocock/skills.
· Replaces: hand-written “ask me clarifying questions” prompts.
· Alternatives: Superpowers (§1.1).

1.12 Claude-Red — offensive security skills

· What: 78 skills across 23 categories: SQLi, XSS, SSRF, SSTI, shellcode, EDR evasion, ADCS, wireless, cloud, mobile, exploit dev.
· When: Authorized red-team engagements, bug bounty triage, CTF prep, operator training.
· Install:
  ```bash
  git clone https://github.com/SnailSploit/claude-red ~/.claude/skills/claude-red
  # or sparse checkout:
  git clone --filter=blob:none --sparse https://github.com/SnailSploit/claude-red
  cd claude-red && git sparse-checkout set Skills/web Skills/active-directory
  ```
· Replaces: manual methodology notes.
· Alternatives: Cloudflare security-audit-skill (§9.2) for defensive audits.

1.13 Karpathy Skills

· What: Turns Karpathy’s LLM-coding pitfalls into guardrails: Think Before Coding / Simplicity First / Surgical Changes / Goal-Driven Execution.
· When: Agent is over-engineering or making unnecessary edits.
· Install: npx skills add multica-ai/andrej-karpathy-skills
· Replaces: repeated “don’t over-engineer” instructions.
· Alternatives: Ponytail (§1.14).

1.14 Ponytail

· What: Makes the agent think like “the laziest senior dev in the room” — best code is code not written.
· When: Agent is adding abstractions you didn’t ask for.
· Install: single-prompt install from repo README.
· Replaces: Karpathy Skills for the minimalism angle.
· Alternatives: Karpathy Skills (§1.13).

---

2. Research & Context

2.1 Graphify

· What: Turns any codebase (docs, SQL schemas, PDFs) into a queryable knowledge graph. Local deterministic AST parsing; every edge explained; no vector store.
· When: Onboarding to a large repo, impact analysis, “where is X defined and who calls it?”
· Install:
  ```bash
  uv tool install graphifyy
  graphify install
  # then: graphify map ./repo
  ```
  (Note the double y — graphifyy is the PyPI package.)
· Replaces: grep + reading files manually.
· Alternatives: Understand (§2.3).

2.2 Agent Reach

· What: Unified entry agent-reach <channel> <action> for reading web, social platforms, podcasts, GitHub, YouTube, V2EX.
· When: Research tasks requiring live external sources.
· Install:
  ```bash
  pip install "https://github.com/Panniantong/agent-reach/archive/main.zip"
  agent-reach install --env=auto
  ```
  Or with uv: uv tool install https://github.com/Panniantong/Agent-Reach/releases/latest/download/agent-reach.zip && agent-reach setup.
· Replaces: manual browser research.
· Alternatives: Last 30 Days (§2.4) for time-boxed research.

2.3 Understand

· What: Builds a traceable mental model before touching unfamiliar code — both “how it works now” and “why it became this way.”
· When: First day on a new codebase; before a risky refactor.
· Install: npx skills add Egonex-AI/Understand-Anything
· Replaces: ad-hoc code reading.
· Alternatives: Graphify (§2.1).

2.4 Last 30 Days

· What: Researches any topic across Reddit, X, YouTube, HN, Polymarket, and the web for the last 30 days, then synthesizes a cited summary.
· When: Trend checks, competitive research, “what’s the community saying right now?”
· Install: npx skills add mvanhorn/last30days-skill
· Replaces: manual social listening.
· Alternatives: Agent Reach (§2.2) for arbitrary-time research.

2.5 Career-Ops

· What: Open-source AI job-hunting agent: scans boards, scores jobs 1–5 against your CV, tailors ATS resume/cover letter, interview prep, application tracking.
· When: Active job search.
· Install: see career-ops-hq/career-ops README.
· Replaces: manual spreadsheet job tracking.
· Alternatives: none comparable.

2.6 Anything (router meta-skill)

· What: Matches “use anything to do X” to the best of 62 xxx-anything Agent Skills, auto-installs, and hands off.
· When: You don’t know which skill to install.
· Install: npx skills add justjavac/anything-skill
· Replaces: browsing skill directories.
· Alternatives: manual npx skills add.

2.7 REA — Reverse Engineer Anything

· What: Unifies binaries, APKs, Electron, firmware, web runtimes into MCP + CLI for evidence-backed reverse engineering.
· When: Security research, malware analysis, legacy integration.
· Install: see morluto/rea README.
· Replaces: manual Ghidra/IDA workflows.
· Alternatives: Claude-Red (§1.12) for offensive skills.

---

3. Design & Frontend

3.1 UI UX Pro Max

· What: Design intelligence across web/mobile: 50+ styles, 161 palettes, 57 font pairings, 99 UX guidelines, 25 chart types, 10+ stacks.
· When: Any UI work where you want a coherent design system, not just “make it pretty.”
· Install:
  ```bash
  npm install -g uipro-cli
  uipro init --ai claude
  ```
· Replaces: generic “use Tailwind” instructions.
· Alternatives: Astryx (§3.6) for Meta’s design system; Hallmark (§3.2) for anti-slop themes.

3.2 Hallmark — anti-AI-slop design skill

· What: 50 design themes, 57-gate slop test, hard aesthetic floor. Anti-AI-slop design skill for Claude Code, Cursor, Codex.
· When: Output looks like “every other AI website.”
· Install:
  ```bash
  npx skills add nutlope/hallmark -g
  # or plugin:
  /plugin marketplace add nutlope/hallmark
  /plugin install hallmark@hallmark
  ```
  Browser checks need npm i -g puppeteer-core + Chrome.
· Replaces: generic template aesthetics.
· Alternatives: Taste (§3.3), Impeccable (§3.4), Unslop (§3.5).

3.3 Taste

· What: Reads the brief to infer direction, then applies three knobs + hard rules to constrain layout, motion, density; browser consistency checks before delivery.
· When: You want the agent to choose a design direction instead of defaulting.
· Install: npx skills add Leonxlnx/taste-skill
· Replaces: “make it look good” prompts.
· Alternatives: Hallmark (§3.2).

3.4 Impeccable

· What: Design vocabulary for coding agents: polish/bolder to steer, critique/audit to review, catches AI slop before it ships. 63-rule slop detector, P0–P3 audit findings.
· When: Design review pass; before shipping any UI.
· Install:
  ```bash
  npx impeccable install
  # then in agent:
  /impeccable init
  ```
· Replaces: manual design review.
· Alternatives: Hallmark (§3.2), Unslop (§3.5).

3.5 Unslop

· What: Finds the slop first (purple gradients, glows, emoji labels), then rebuilds each screen pass by pass. Works with Claude Code, Codex, Google Antigravity.
· When: You already have a vibecoded UI and need it to look designed.
· Install:
  ```bash
  npm install -D playwright && npx playwright install chromium
  # then install as Claude Code plugin or copy skill folder
  ```
  Repo: heydamir/unslop (CC BY 4.0 — keep attribution).
· Replaces: full redesign.
· Alternatives: Impeccable (§3.4).

3.6 Astryx — Meta’s React design system

· What: Meta’s open-source React design system powering 13,000+ internal apps; 150+ accessible components; built-in MCP server for Claude Code, Cursor, Copilot.
· When: You want a production-proven component system, not a style guide.
· Install: via MCP — connect the docs site or astryx mcp. Repo: meta/astryx.
· Replaces: building your own component library.
· Alternatives: shadcn/ui + UI UX Pro Max (§3.1).

3.7 21st MCP (formerly Magic MCP)

· What: Search 10,000+ React/Tailwind components and lift them into your editor.
· When: You need a specific component (pricing table, command menu, chart) fast.
· Install:
  ```bash
  npx @21st-dev/cli@latest init --client <cursor|claude|vscode|windsurf|codex>
  ```
  Get API key at 21st.dev/mcp.
· Replaces: hand-coding every component.
· Alternatives: Astryx (§3.6).

3.8 Hairline

· What: 33 isometric line figures that react to the pointer; React and any DOM.
· When: You need a distinctive, lightweight interactive visual — not another hero illustration.
· Install: npm i @lucasmarkes/hairline (see repo lucasmarkes/hairline).
· Replaces: static SVG illustrations.
· Alternatives: none.

3.9 Official Anthropic design skills

· frontend-design — bold React + Tailwind UI. npx skills add anthropics/skills --skill frontend-design.
· web-artifacts-builder — shadcn HTML artifacts, single-file self-contained.
· canvas-design — visual art to PNG/PDF via design philosophy.
· algorithmic-art — generative p5.js art with seeded randomness.
· slack-gif-creator — Slack-ready animated GIFs (128×128 emoji constraints).
· When: You want Anthropic’s baseline design taste before adding community packs.
· Install: all via anthropics/skills.

3.10 ai-design-skills (elayadesign)

· What: Design skills for AI coding tools: landing-page-design (full visual system + conversion copy), figma-designer (variables, auto-layout, named styles).
· When: Landing pages and Figma-to-code workflows.
· Install:
  ```bash
  npx skills add elayadesign/ai-design-skills -g
  # manual:
  mkdir -p .claude/skills
  git clone https://github.com/elayadesign/ai-design-skills.git /tmp/ai-design-skills
  cp -r /tmp/ai-design-skills/skills/<skill-name> .claude/skills/
  ```
· Replaces: manual design-to-code translation.
· Alternatives: UI UX Pro Max (§3.1).

3.11 asfakulsiam-motomation-design

· What: Motion-first web design skill: art direction → build → validation.
· When: You need motion design, not just static layout.
· Install: npx skills add asfakulsiam/asfakulsiam-motomation-design
· Replaces: ad-hoc animation prompts.
· Alternatives: Hairline (§3.8) for interactive figures.

---

4. Prompt Engineering

4.1 Prompt Master

· What: All-purpose prompt engineering expert; turns a messy brain-dump into a clean task spec.
· When: Before any complex task.
· Install:
  ```bash
  npx skills add https://github.com/nidhinjs/prompt-master --skill prompt-master
  # or:
  git clone https://github.com/nidhinjs/prompt-master.git ~/.claude/skills/prompt-master
  ```
· Replaces: writing prompts by hand.
· Alternatives: Opus Optimizer (§4.4), Fable Optimizer (§4.5).

4.2 Grill Me

· What: Keeps asking until your idea is clear; walks every branch of the decision tree.
· When: You have a vague idea and want it stress-tested.
· Install: part of mattpocock/skills — npx skills@latest add mattpocock/skills, include grill-me.
· Replaces: “ask me clarifying questions.”
· Alternatives: Anything router (§2.6).

4.3 How To

· What: For when you don’t know what to ask; maps the exact execution steps first.
· When: Unfamiliar domain, need a plan before prompting.
· Install: community skill — verify current repo before use.
· Replaces: exploratory prompting.
· Alternatives: Grill Me (§4.2).

4.4 Opus Optimizer (prompt-opus55)

· What: Rewrites a raw prompt into a Claude-Opus-5.5-conformant prompt; recommends API parameters from official Anthropic docs.
· When: You’re targeting Opus 5.5 specifically.
· Install: CheswickDEV/claude-opus-5.5-prompt-optimizer — invoke /prompt-opus55 <raw prompt>.
· Replaces: manual prompt tuning.
· Alternatives: Fable Optimizer (§4.5).

4.5 Fable Optimizer

· What: Audits and tunes prompts, CLAUDE.md, skills, and harnesses for Claude Fable 5.2. Two modes: symptom lookup and audit.
· When: You’re on Fable 5.2 and behavior is off.
· Install:
  ```bash
  /plugin marketplace add sktjgudals/fable-5-2-prompting
  /plugin install fable-5-2-prompting@fable-5-2-prompting
  ```
· Replaces: guesswork.
· Alternatives: Opus Optimizer (§4.4).

4.6 Personal Voice

· What: Interviews you before drafting, then preserves your actual voice across writing, email, X, blogs, LinkedIn while screening for AI slop.
· When: Any customer-facing writing.
· Install:
  ```bash
  git clone https://github.com/alicejt/personal-voice.git ~/.claude/skills/personal-voice
  ```
  Then: Interview me to create my personal voice profile.
· Replaces: “write in my style” prompts.
· Alternatives: Anti-AI (§4.7), Humanizer (§10.3).

4.7 Anti-AI Writing

· What: Strips banned words (delve, unlock, leverage, robust, harness, showcase, vibrant + 50 others), banned phrases, banned structures (em dashes, rule of three, bold bullet titles). Returns clean rewrite + diagnosis.
· When: Any draft that smells like AI.
· Install: npx skills add avectats7/anti-ai-writing
· Replaces: Humanizer (§10.3) for structure-level fixes.
· Alternatives: Humanizer (§10.3).

4.8 Write a Skill

· What: Builds, tests, and improves Claude Skills; turns any prompt you reuse into a Skill.
· When: You keep re-pasting the same prompt.
· Install: part of mattpocock/skills (upstream now writing-great-skills). Repo root is the stable fallback: github.com/mattpocock/skills.
· Replaces: ad-hoc prompt libraries.
· Alternatives: Anthropic skill-creator.

4.9 Hand Off

· What: Compresses the whole chat into a handoff document for the next session.
· When: Context window is full; switching sessions.
· Install: part of mattpocock/skills.
· Replaces: manually summarizing.
· Alternatives: Claude-Mem (§1.3).

---

5. Marketing & Growth

All from coreyhaines31/marketingskills (33+ skills). Install all or pick:

```bash
npx skills add coreyhaines31/marketingskills
# or specific:
npx skills add coreyhaines31/marketingskills --skill page-cro copywriting seo-audit
# or plugin:
/plugin marketplace add coreyhaines31/marketingskills
/plugin install marketing-skills
```

Skill What When Replaces
seo-audit On-page SEO: technical, content, titles, local, AI search Before/after every launch SEMrush/Ahrefs manual audits
programmatic-seo Pages at scale from data: templates, URL systems, quality gates City × service pages, pSEO hand-built page factories
ai-seo Rank inside AI answers (AEO, GEO, LLMO, AI Overviews) New content strategy guesswork
cro Lift page + form conversion Low conversion rates A/B test guessing
ad-creative Headlines, primary text, static ad batches at scale Paid acquisition manual ad variants
marketing-psychology Mental models, biases, persuasion, pricing psychology Pricing pages, offers generic “make it persuasive”
social Posts for LinkedIn, X, Instagram, TikTok, Facebook Content calendar manual posting
copywriting Homepage, landing, pricing, feature copy Any page rewrite blank-page copywriting
content-strategy Pillars, clusters, editorial calendar Content planning spreadsheet chaos
video Scripts + produces video (AI tools, code, screen recording, avatars) Video content manual scripting
emails Welcome, onboarding, nurture, winback flows Lifecycle email Klaviyo templates
pricing Tiers, value metrics, annual/monthly, price increases Monetization gut-feel pricing

Standalone add-on: pillar-content-architecture from rampstackco/claude-skills — hub-and-cluster authority. npx skills add rampstackco/claude-skills.

Alternatives: None comparable; this is the de facto marketing skill pack.

---

6. Finance

All from anthropics/financial-services-plugins.

Skill What When Install
dcf-model DCF valuation: WACC, terminal value, sensitivity Valuing a company /plugin install dcf-model
3-statement-model Income statement + balance sheet + cash flow Full financial model /plugin install 3-statement-model
lbo-model Sources & Uses, debt schedules, IRR/MOIC PE / buyout analysis /plugin install lbo-model
comps-analysis Peer benchmarking, valuation multiples, statistics Relative valuation /plugin install comps-analysis
pitch-deck Populate IB PowerPoint templates from Excel/CSV/PDF Investor decks /plugin install pitch-deck

Replaces: manual Excel modeling.
Alternatives: pricing skill (§5) for SaaS monetization.

---

7. Operations

Skill What When Install
sop-builder Clean SOPs with decision points, escalation Documenting a process mfwarren/entrepreneur-claude-skills → skills/operations/sop-builder
incident-postmortem Blameless postmortems: verified timeline, root cause, owned actions After every incident workspace-templates/ai-agent-templates → templates/skills/incident-postmortem
business-case ROI + business cases: Conservative/Base/Aggressive, TCO, NPV Justifying spend yohayetsion/product-org-os → skills/business-case
launch-runbook Pre-launch checks, DNS cutover, rollback Every go-live rampstackco/claude-skills → skills/launch-runbook
internal-comms 3P updates, newsletters, incident reports Status communication anthropics/skills → skills/internal-comms
xlsx Excel with live formulas; zero formula errors Financial/ops spreadsheets anthropics/skills → skills/xlsx

Replaces: Notion templates, manual runbooks.
Alternatives: BMAD for process ceremony (§1.4).

---

8. Legal

All from borghei/Claude-Skills under legal/.

Skill What When Install
contract-review Clause-by-clause review: risk scoring, prioritized redlines, missing-clause detection Vendor/MSA review borghei/Claude-Skills → legal/contract-review
nda-triage GREEN/YELLOW/RED classification, 10-point screening checklist High-volume NDAs legal/nda-triage
legal-risk-assessment 5×5 Severity × Likelihood matrix, risk register, escalation triggers Deal risk review legal/legal-risk-assessment
privacy-compliance GDPR, CCPA, LGPD, POPIA, PIPEDA, PDPA, Privacy Act AU, PIPL, UK GDPR Privacy policy, DPA legal/privacy-compliance
docx (Anthropic) Word docs with tracked changes (<w:ins>/<w:del>) Redlining anthropics/skills → skills/docx
sql-queries Natural language → BigQuery, PostgreSQL, MySQL Ad-hoc data pulls phuryn/pm-skills → pm-data-analytics/skills/sql-queries

Replaces: manual legal review for routine matters.
Alternatives: Anthropic claude-for-legal (skill names differ: review, nda-review, reg-gap-analysis).

---

9. Security

9.1 Claude-Red

See §1.12. Offensive security skill library.

9.2 security-audit-skill (Cloudflare)

· What: Multi-phase security audits with verified findings; seeded Cloudflare’s vulnerability discovery harness.
· When: Defensive audit before launch or after a dependency update.
· Install: npx skills add cloudflare/security-audit-skill
· Replaces: manual security checklist.
· Alternatives: Claude-Red (§1.12) for offensive.

---

10. Video & Writing

10.1 OpenMontage

· What: World’s first open-source agentic video production system: 12 production pipelines, 100+ tools, 700+ skill/production-knowledge files.
· When: End-to-end video production from a coding assistant.
· Install:
  ```bash
  # Prereqs: Python 3.10+, Node 22.x/24.x/26.x (patched), FFmpeg
  git clone https://github.com/OpenMontageInc/OpenMontage.git
  cd OpenMontage && make setup
  ```
· Replaces: manual NLE workflow.
· Alternatives: Hyperframes (§10.2).

10.2 Hyperframes (HeyGen)

· What: Agents write each scene as HTML; HyperFrames previews and renders deterministic MP4.
· When: Code-driven video, deterministic output.
· Install: see heygen-com/hyperframes README.
· Replaces: timeline-based editing.
· Alternatives: OpenMontage (§10.1).

10.3 Humanizer

· What: Detects and rewrites 29 AI-generated writing patterns based on Wikipedia’s “AI writing signs” guide.
· When: Any text that needs to sound human.
· Install: npx skills add blader/humanizer
· Replaces: manual editing.
· Alternatives: Anti-AI (§4.7), Personal Voice (§4.6).

10.4 ADHD

· What: Adapts AI output for ADHD brains: shorter answers, one idea at a time, no walls of text; ~50% token savings.
· When: You want concise, scannable output.
· Install: npx skills add ayghri/i-have-adhd
· Replaces: “be concise” instructions.
· Alternatives: Caveman (§1.7).

10.5 PPT Master

· What: Turns PDF, DOCX, URL, Markdown, or pasted text into editable .pptx with brand/style/layout workspaces.
· When: Deck from any source material.
· Install: npx skills add hugohe3/ppt-master
· Replaces: manual slide building.
· Alternatives: pitch-deck (§6).

10.6 Diagram Design

· What: Compiles system explanations, decision logic, or draw.io/Mermaid sketches into static diagrams ready to screenshot/export as PNG/SVG via an editorial design system.
· When: Architecture diagrams that don’t look like Mermaid defaults.
· Install: npx skills add cathrynlavery/diagram-design
· Replaces: Mermaid aesthetic.
· Alternatives: archify (§10.7).

10.7 archify

· What: Turns any idea, plan, or codebase into interactive HTML diagrams — explore, customize, share.
· When: Interactive architecture docs.
· Install: npx skills add tt-a1i/archify
· Replaces: static diagrams.
· Alternatives: Diagram Design (§10.6).

---

11. Self-Hosted SaaS Replacements

Category Tool Replaces What it is Install / Deploy
Database UI NocoDB Airtable Spreadsheet views on MySQL/Postgres/SQLite docker run nocodb/nocodb or nocodb/nocodb repo
Forms Formbricks Qualtrics In-app, website, link, email surveys formbricks/formbricks self-host
Analytics Umami Google Analytics Cookie-free, privacy-first analytics umami-software/umami self-host
CRM Twenty Salesforce Contacts, deals, pipelines, configurable records twentyhq/twenty — cloud or Docker
Support Chatwoot Intercom/Zendesk Omni-channel inbox, live chat chatwoot/chatwoot self-host
E-signature Documenso DocuSign Document e-signing documenso/documenso self-host
Invoicing InvoiceNinja Paid invoicing apps Invoices, quotes, projects, time tracking invoiceninja/invoiceninja self-host
PDF Stirling-PDF Adobe Acrobat Edit, merge, split, sign, redact, OCR, convert Stirling-Tools/Stirling-PDF Docker
Documents Paperless-ngx Paper files Scan, OCR, index, auto-sort by sender/type/tags paperless-ngx/paperless-ngx self-host
Social scheduling Postiz Buffer Schedule across social channels; agentic gitroomhq/postiz-app cloud/self-host
Newsletters Listmonk Mailchimp High-performance mailing lists; single binary knadh/listmonk self-host
Publishing Ghost Substack Publishing, newsletters, memberships TryGhost/Ghost cloud/self-host
Screen recording Cap Loom Shareable screen recordings; desktop app CapSoftware/Cap
Video calls Jitsi Meet Zoom In-browser video conferences jitsi/jitsi-meet self-host
Whiteboard Excalidraw Paid whiteboards Hand-drawn diagrams and sketches excalidraw/excalidraw in-browser
Passwords KeePassXC 1Password Offline password manager; desktop app keepassxreboot/keepassxc
Files Nextcloud Google Drive Files, sharing, sync on your server nextcloud/server self-host

Rule: self-host when data residency, cost, or vendor lock-in matters. Use the hosted/cloud option when speed matters more.

---

12. Architecture Patterns (design contract)

Every app built with this stack should default to one of these five patterns:

Pattern What When Anti-pattern to avoid
Microservices Independent deployable services, each owning a business capability and its DB Team > 10, domains have different scaling needs distributed monolith
Event-Driven Service publishes an event; consumers react independently Async workflows, fan-out, audit trails synchronous chains
CQRS Separate read model and write model Read/write loads differ, complex read queries one model for everything
Saga Sequence of local transactions + compensating actions Multi-service workflows with failure paths distributed 2PC
Circuit Breaker CLOSED → OPEN → HALF-OPEN; fail fast on unhealthy dependency Any remote call infinite retries

System design roadmap (6 stages)

1. Internet Basics — client-server, DNS, HTTP vs HTTPS, TCP vs UDP, REST vs GraphQL, 4xx vs 5xx.
2. Databases — SQL vs NoSQL, indexing, ACID vs BASE, replication, sharding.
3. APIs & Communication — request-response, REST, GraphQL, gRPC/Protobuf, WebSockets, message queues.
4. Caching — cache-aside, write-through vs write-back, TTL, invalidation, Redis, CDN.
5. Scaling & Load Balancing — vertical vs horizontal, LB algorithms, stateless vs stateful, read replicas, background workers, bottlenecks.
6. Auth & Security — authn vs authz, sessions/cookies/JWT, OAuth 2.0/OIDC, hashing/salting, TLS, OWASP Top 10.

---

13. Post-Launch Checklist

1. robots.txt — User-agent: * / Allow: /; verify with a robots.txt validator.
2. Google Search Console — submit XML sitemap.
3. Bing Webmaster Tools — install and submit.
4. Microsoft Clarity — install for session recordings + heatmaps.
5. Google Business Profile — create/claim; link services.
6. One landing page per service — yourbusiness.com/services/<service>; title format <Service> in <Serving Area>.
7. Reviews everywhere — Google, Yelp, Trustpilot, Facebook.
8. PageSpeed Insights — fix Core Web Vitals before scaling traffic.
9. Sitemap production URLs — verify Search Console coverage; monitor 404s daily.
10. Redirect fixes — first two weeks: fix missing redirects as they appear.

---

14. Recommended stacks by use case

Solo founder / MVP

Superpowers → UI UX Pro Max → Marketing Skills → NocoDB + Twenty → Post-launch checklist.

Agency / client work

Superpowers → Hallmark + Impeccable → Marketing Skills (all) → Legal pack → BMAD for process.

Enterprise / regulated

Superpowers → Astryx → Finance pack → Legal pack → Cloudflare security-audit → CQRS + Saga → self-hosted NocoDB/Twenty/Documenso.

Content / media

OpenMontage or Hyperframes → Humanizer + Personal Voice → Marketing Skills (social, video) → Ghost/Listmonk.

Security research

Claude-Red → Graphify → REA → security-audit-skill.

---

15. Anti-patterns to avoid

· Installing all 30+ packs at once — start with Superpowers + Context7 + Claude-Mem, add domain packs as needed.
· Using Caveman and Humanizer on the same output — they fight each other.
· Running Hallmark and UI UX Pro Max simultaneously without a direction — pick one as the aesthetic authority.
· Self-hosting every SaaS replacement on day one — use cloud options until data/cost forces self-host.
· Skipping the post-launch checklist — most “launched” sites are invisible for weeks because of missing GSC/sitemap/robots.

```
