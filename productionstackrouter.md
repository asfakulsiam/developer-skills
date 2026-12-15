Production Stack Router — Master SKILL.md

This is the meta-skill — a routing and enforcement layer that sits above every skill in the chat. It exists so the agent never has to "search" for which skill to use, never mixes conflicting skills, and always executes fast and consistent.

It is self-contained: every skill, repo, plugin, and self-hosted tool from the entire conversation is listed here with tier, domain, when to use, how to install, and paid vs self-hosted. The agent reads this one file and routes.

---

```markdown
---
name: production-stack-router
description: >
  Master routing skill for a production-grade AI development stack. Contains
  every skill, plugin, MCP server, and self-hosted tool needed to build and
  ship a production app. Enforces tier-based selection, slot locking (one
  skill per category), conflict rules, and anti-slop contracts. Use this
  BEFORE installing or invoking any other skill. Route, don't search.
license: MIT
version: 1.0.0
---

# Production Stack Router

## 0. Non-negotiable protocol (read first)

The agent operating under this skill MUST follow these rules in order:

1. **INSTALL Tier 0 before doing anything else.** No exceptions.
2. **Pick exactly ONE skill per Tier-1 slot** and log the choice in `/.agent/stack.lock.md`.
3. **NEVER install two skills from the same slot.** If you do, remove the weaker one immediately.
4. **NEVER invoke a Tier-2 skill without stating which task it serves.**
5. **NEVER invent a skill name.** If it's not in this file, it doesn't exist.
6. **Check the Conflict Matrix (§4) before combining anything.**
7. **Declare the paid vs self-host decision** for every SaaS replacement used.
8. **Run the Anti-Slop Contract (§10) on every deliverable** before returning it.

> **Fast execution rule:** If a task maps to a row in the Routing Table (§3), execute that row. Do not search, browse, or "consider alternatives." The row is the answer.

> **No-slop rule:** If a deliverable would fail §10, do not return it. Fix it first or refuse.

---

## 1. Tier System

| Tier | Meaning | Rule |
|---|---|---|
| **Tier 0** | Foundation. Always installed. | MUST install. MUST keep enabled. |
| **Tier 1** | Slot-based. One per category. | MUST pick exactly one. MUST log it. MUST NOT mix. |
| **Tier 2** | Situational. Task-specific. | Install only when a row in §3 calls for it. |
| **Tier 3** | Self-hosted SaaS replacements. | Decide paid vs self-host per §9. |
| **Tier 4** | Reference (patterns, checklists). | Read-only. No install. |

---

## 2. Tier 0 — Foundation (always on)

| Skill | What | When | Install | Paid / OSS |
|---|---|---|---|---|
| **Superpowers** | Planning + TDD + debugging + subagent orchestration | Every task, before any code | `/plugin marketplace add obra/superpowers-marketplace` → `/plugin install superpowers@superpowers-marketplace` | OSS |
| **Context7** | Live, version-exact library docs via MCP | Any time you touch an API you're <100% sure of | `claude mcp add context7 -- npx -y @upstash/context7-mcp` | OSS (free) |
| **Claude-Mem** | Persistent memory across sessions | Every session on a multi-session project | `npx claude-mem install` | OSS |
| **Agent Skills (Anthropic)** | Baseline skill format + `docx` / `pdf` / `pptx` / `xlsx` / `frontend-design` / `webapp-testing` / `mcp-builder` / `skill-creator` / `internal-comms` | Always | `/plugin marketplace add anthropics/skills` → install what's needed | OSS |

**Verify Tier 0 is live** with the agent command `help me plan this feature`. If Superpowers responds, Tier 0 is healthy.

---

## 3. Tier 1 — Slot Locks (pick ONE per slot, NEVER two)

The agent MUST declare one pick per row in `/.agent/stack.lock.md` before executing. If a second is picked later, it MUST replace the first with a one-line reason.

| Slot | Pick ONE | Also acceptable | NEVER pick together | Why |
|---|---|---|---|---|
| **Workflow framework** | **Superpowers** (default) | BMAD · GStack · GSD | Any two of these | They all define planning cadence; two = contradiction |
| **Design authority** | **UI UX Pro Max** (default) | Hallmark · Taste · Impeccable · Unslop · Astryx | Any two of these | They all define aesthetic direction |
| **Motion skill** | **asfakulsiam-motomation-design** | Hairline | — | Only two motion-relevant skills exist; motomation is the full system |
| **Anti-slop (design)** | **Impeccable** (default) | Hallmark · Unslop · Taste | Any two | Each has its own slop detector; two fight |
| **Anti-slop (writing)** | **Anti-AI Writing** (default) | Humanizer | Both together | Anti-AI strips structures; Humanizer rewrites patterns — pick one |
| **Prompt authoring** | **Prompt Master** | Grill Me (clarify) · Opus/Fable Optimizer (polish) | Opus + Fable together | Optimizers are target-model specific |
| **Token compression** | **Headroom** (default for tool output) | Caveman (for chat brevity) | Both simultaneously | Both compress; double-compression loses facts |
| **Research** | **Graphify** (code) · **Agent Reach** (web) · **Last 30 Days** (social/trend) · **Understand** (codebase onboarding) | — | — | Each covers a different source type |
| **Codebase onboarding** | **Understand** (default) | Graphify | — | Understand = mental model; Graphify = structure map |
| **Memory / handoff** | **Claude-Mem** (default) | Hand Off (Matt Pocock) | — | Handoff is manual; Mem is automatic |
| **Minimalism guard** | **Karpathy Skills** (default) | Ponytail | Both | Same job |
| **Config pack** | **ECC** (all-in-one) | Superpowers + Claude-Mem + GSD combo | ECC + the combo | ECC already contains the combo |

**Slot lock format** (write this to `/.agent/stack.lock.md`):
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
minimalism: karpathy-skills

```

---

## 4. Conflict Matrix (NEVER combine)

| Combination | Why it breaks | Use instead |
|---|---|---|
| Caveman + Humanizer | Caveman strips grammar; Humanizer rewrites grammar → fight | Caveman for chat; Humanizer for prose |
| Hallmark + UI UX Pro Max | Both define palette/type systems | Pick one as authority |
| Hallmark + Taste + Impeccable | Three design directors, one canvas | One as authority, one as reviewer |
| Anti-AI + Humanizer | Both rewrite the same paragraph | Anti-AI for structure, Humanizer for tone |
| Superpowers + BMAD | Two planning ceremonies | One framework |
| Superpowers + GStack | Two slash-command systems | One framework |
| ECC + anything in Core slot | ECC already contains Core | ECC alone |
| Astryx + shadcn generation | Two component libraries | Astryx as system, shadcn for gaps only |
| Opus Optimizer + Fable Optimizer | Different target models | Match to model in use |
| Claude-Mem + GSD memory | Duplicate stores | Claude-Mem |
| Graphify + Understand on same repo, same task | Redundant | Pick by task (structure vs mental model) |

---

## 5. Routing Table (task → exact stack)

**Execute this row verbatim. No searching.**

| Task | Tier 0 | Tier 1 Pick | Tier 2 (add if needed) | Self-host (if relevant) |
|---|---|---|---|---|
| **New feature / bug fix** | Superpowers + Context7 | workflow=superpowers · minimalism=karpathy | — | — |
| **Greenfield product (MVP)** | Superpowers + Context7 + Claude-Mem | workflow=superpowers · design=ui-ux-pro-max · prompt=prompt-master | BMAD if you want ceremony · GStack for slash-commands | NocoDB, Twenty, Umami, Formbricks |
| **Agency / client work** | Superpowers + Context7 | workflow=superpowers · design=hallmark · anti_slop_design=impeccable | Marketing Skills (full) · Legal pack | Ghost, Listmonk, Postiz |
| **Enterprise / regulated** | Superpowers + Context7 | workflow=bmad · design=astryx · anti_slop_design=impeccable | Finance pack · Legal pack · Cloudflare security-audit | Twenty, Documenso, Nextcloud, Chatwoot |
| **Solo founder / ship fast** | Superpowers + Context7 | workflow=superpowers · design=ui-ux-pro-max | Marketing Skills (all) | NocoDB, Twenty, InvoiceNinja |
| **Content / media** | Superpowers + Context7 | workflow=superpowers · anti_slop_writing=anti-ai | OpenMontage or Hyperframes · Humanizer | Ghost, Listmonk, Cap, Postiz |
| **Security research (authorized)** | Superpowers + Context7 | research_code=graphify | Claude-Red · REA | — |
| **Security audit (defensive)** | Superpowers + Context7 | — | Cloudflare security-audit-skill | — |
| **Codebase onboarding** | Context7 | onboarding=understand | Graphify for structure map | — |
| **UI work (new screen)** | Superpowers | design=ui-ux-pro-max · anti_slop_design=impeccable · motion=motomation-design | 21st MCP for components · Hairline for interactive figures | — |
| **Design review** | — | anti_slop_design=impeccable | Unslop if existing UI is sloppy | — |
| **Landing page** | Superpowers | design=ui-ux-pro-max · anti_slop_writing=anti-ai | elayadesign ai-design-skills · Marketing Skills (copywriting, cro) | — |
| **Prompt authoring** | — | prompt=prompt-master | Grill Me (clarify) · Opus or Fable Optimizer (polish) | — |
| **Marketing copy** | — | anti_slop_writing=anti-ai | Marketing Skills (copywriting, social, emails) · Personal Voice | — |
| **SEO audit** | — | — | Marketing Skills (`seo-audit`, `ai-seo`, `programmatic-seo`) | — |
| **Growth / CRO** | — | — | Marketing Skills (`cro`, `ad-creative`, `marketing-psychology`, `pricing`) | — |
| **Finance model** | — | — | Anthropic financial-services-plugins: `dcf-model`, `3-statement-model`, `lbo-model`, `comps-analysis`, `pitch-deck` | — |
| **Legal review** | — | — | borghei legal pack: `contract-review`, `nda-triage`, `legal-risk-assessment`, `privacy-compliance` · `docx` | — |
| **Ops / SOP / incident** | — | — | `sop-builder`, `incident-postmortem`, `business-case`, `launch-runbook`, `internal-comms`, `xlsx` | — |
| **Video** | — | — | OpenMontage OR Hyperframes | Cap (screen recording) |
| **Deck / PPT** | — | — | PPT Master OR `pitch-deck` | — |
| **Diagram / architecture doc** | — | — | Diagram Design OR archify | Excalidraw |
| **Research (web / social)** | — | research_web=agent-reach · research_social=last-30-days | — | — |
| **Job search** | — | — | Career-Ops | — |
| **Data pull / SQL** | — | — | `sql-queries` (phuryn/pm-skills) | — |
| **Self-host stack setup** | — | — | — | See §6 |
| **Post-launch** | — | — | See §7 | — |

**If a task has no row:** stop. Ask the user. Never improvise a stack.

---

## 6. Tier 3 — Self-Hosted SaaS Replacements (paid vs self-host)

**Rule:** self-host when data residency, cost, or vendor lock-in matters. Use the cloud option when speed matters more.

| Category | Tool | Replaces | Cloud / Paid option | Self-host | Decision trigger |
|---|---|---|---|---|---|
| Database UI | **NocoDB** | Airtable | ✅ Cloud (paid tiers) | ✅ Docker | Self-host unless team <3 and speed wins |
| Forms | **Formbricks** | Qualtrics | ✅ Cloud | ✅ Docker | Self-host for PII; cloud for quick launch |
| Analytics | **Umami** | Google Analytics | ✅ Cloud | ✅ Docker | Self-host always (cookie-free, tiny) |
| CRM | **Twenty** | Salesforce | ✅ Cloud | ✅ Docker | Self-host for >10 users; cloud for <10 |
| Support | **Chatwoot** | Intercom / Zendesk | ✅ Cloud | ✅ Docker | Self-host for PII; cloud for <5 agents |
| E-signature | **Documenso** | DocuSign | ✅ Cloud | ✅ Docker | Self-host if legal data matters |
| Invoicing | **InvoiceNinja** | Paid invoicing | ✅ Cloud | ✅ Docker | Cloud for <20 invoices/mo; self-host above |
| PDF | **Stirling-PDF** | Adobe Acrobat | ❌ No cloud | ✅ Docker / desktop | Self-host always |
| Documents | **Paperless-ngx** | Paper files | ❌ No cloud | ✅ Self-host | Self-host always |
| Social scheduling | **Postiz** | Buffer | ✅ Cloud | ✅ Self-host | Cloud for <5 accounts |
| Newsletters | **Listmonk** | Mailchimp | ❌ No cloud | ✅ Single binary | Self-host always |
| Publishing | **Ghost** | Substack | ✅ Cloud (paid) | ✅ Self-host | Cloud for <1k subs; self-host above |
| Screen recording | **Cap** | Loom | ✅ Cloud | ✅ Desktop app | Desktop always |
| Video calls | **Jitsi Meet** | Zoom | ✅ hosted (public instance) | ✅ Docker | Public instance for internal; self-host for compliance |
| Whiteboard | **Excalidraw** | Paid whiteboards | ✅ excalidraw.com | ✅ Self-host | Cloud for ad-hoc; self-host for team |
| Passwords | **KeePassXC** | 1Password | ❌ No cloud | ✅ Desktop | Desktop always |
| Files | **Nextcloud** | Google Drive | ❌ No cloud | ✅ Docker | Self-host always for control |

---

## 7. Tier 4 — Reference (read-only)

### 7.1 Architecture defaults (pick one per service boundary)

| Pattern | When | NEVER |
|---|---|---|
| **Microservices** | Team >10, domains scale differently | distributed monolith |
| **Event-Driven** | Async workflows, fan-out, audit trails | sync chains pretending to be async |
| **CQRS** | Read/write loads differ | one model for everything |
| **Saga** | Multi-service workflows with failure paths | distributed 2PC |
| **Circuit Breaker** | Any remote call | infinite retries |

### 7.2 System design roadmap (6 stages)
1. Internet Basics — client-server, DNS, HTTP vs HTTPS, TCP vs UDP, REST vs GraphQL, 4xx vs 5xx
2. Databases — SQL vs NoSQL, indexing, ACID vs BASE, replication, sharding
3. APIs & Communication — request-response, REST, GraphQL, gRPC/Protobuf, WebSockets, queues
4. Caching — cache-aside, write-through vs write-back, TTL, invalidation, Redis, CDN
5. Scaling & Load Balancing — vertical vs horizontal, LB algorithms, stateless vs stateful, replicas, workers
6. Auth & Security — authn vs authz, sessions/cookies/JWT, OAuth 2.0/OIDC, hashing/salting, TLS, OWASP Top 10

### 7.3 Post-launch checklist (run on every deploy)
1. robots.txt — `User-agent: * / Allow: /`; validate
2. Google Search Console — submit sitemap
3. Bing Webmaster Tools — install + submit
4. Microsoft Clarity — install
5. Google Business Profile — claim, link services
6. One landing page per service — `/<service>/<area>`; title `<Service> in <Serving Area>`
7. Reviews everywhere — Google, Yelp, Trustpilot, Facebook
8. PageSpeed Insights — fix Core Web Vitals before scaling traffic
9. Sitemap production URLs — Search Console coverage; daily 404 monitor
10. Redirect fixes — first 2 weeks, fix as they appear

---

## 8. Full Inventory by Domain (reference, do not install from here)

### 8.1 Core (Tier 0)
- Superpowers — `obra/superpowers`
- Context7 — `upstash/context7`
- Claude-Mem — `thedotmack/claude-mem`
- Agent Skills — `anthropics/skills`

### 8.2 Workflow frameworks (Tier 1 slot)
- BMAD Method — `bmad-code-org/BMAD-METHOD` — full agile team as prompts
- GStack — `garrytan/gstack` — Garry Tan's slash-command workflow
- GSD — `gsd-build/get-shit-done` — lightweight spec-driven
- ECC — `affaan-m/ECC` — 68 agents, 286 skills, all-in-one

### 8.3 Minimalism / token (Tier 1 slot)
- Karpathy Skills — `multica-ai/andrej-karpathy-skills` — guardrails
- Ponytail — `DietrichGebert/ponytail` — laziest senior dev
- Caveman — `JuliusBrussee/caveman` — caveman speech, up to 87% savings
- Headroom — `LIghtJUNction/headroom` — pre-LLM compression

### 8.4 Research (Tier 1 slot)
- Graphify — `Graphify-Labs/graphify` — codebase → knowledge graph
- Agent Reach — `Panniantong/Agent-Reach` — web/social/podcast access
- Understand — `Egonex-AI/Understand-Anything` — mental model before edits
- Last 30 Days — `mvanhorn/last30days-skill` — 30-day topic research
- Career-Ops — `career-ops-hq/career-ops` — job search agent
- Anything — `justjavac/anything-skill` — skill router
- REA — `morluto/rea` — reverse engineering

### 8.5 Design (Tier 1 slot)
- UI UX Pro Max — `nextlevelbuilder/ui-ux-pro-max-skill` — 50+ styles, 161 palettes
- Hallmark — `Nutlope/hallmark` — 50 themes, 57-gate slop test
- Taste — `Leonxlnx/taste-skill` — brief → direction
- Impeccable — `pbakaus/impeccable` — 63-rule slop detector
- Unslop — `heydamir/unslop` — rebuild sloppy UI pass-by-pass
- Astryx — `meta/astryx` — Meta's React design system
- 21st MCP — `21st-dev/magic-mcp` — 10k+ components
- Hairline — `lucasmarkes/hairline` — interactive line figures
- ai-design-skills — `elayadesign/ai-design-skills` — landing page + Figma
- asfakulsiam-motomation-design — `asfakulsiam/asfakulsiam-motomation-design` — motion-first
- Anthropic design skills — `frontend-design`, `web-artifacts-builder`, `canvas-design`, `algorithmic-art`, `slack-gif-creator`

### 8.6 Prompting (Tier 1 slot)
- Prompt Master — `nidhinjs/prompt-master`
- Grill Me — `mattpocock/skills` → `grill-me`
- Opus Optimizer — `CheswickDEV/claude-opus-5.5-prompt-optimizer`
- Fable Optimizer — `sktjgudals/fable-5-2-prompting`
- Personal Voice — `alicejt/personal-voice`
- Anti-AI Writing — `avectats7/anti-ai-writing`
- Write a Skill — `mattpocock/skills` → `write-a-skill` (now `writing-great-skills`)
- Hand Off — `mattpocock/skills` → `handoff`

### 8.7 Marketing (Tier 2, full pack)
- Marketing Skills — `coreyhaines31/marketingskills`
  - `seo-audit`, `programmatic-seo`, `ai-seo`, `cro`, `ad-creative`, `marketing-psychology`, `social`, `copywriting`, `content-strategy`, `video`, `emails`, `pricing`
- Standalone: `pillar-content-architecture` — `rampstackco/claude-skills`

### 8.8 Finance (Tier 2)
- `anthropics/financial-services-plugins`: `dcf-model`, `3-statement-model`, `lbo-model`, `comps-analysis`, `pitch-deck`

### 8.9 Operations (Tier 2)
- `sop-builder` — `mfwarren/entrepreneur-claude-skills`
- `incident-postmortem` — `workspace-templates/ai-agent-templates`
- `business-case` — `yohayetsion/product-org-os`
- `launch-runbook` — `rampstackco/claude-skills`
- `internal-comms` — `anthropics/skills`
- `xlsx` — `anthropics/skills`

### 8.10 Legal (Tier 2)
- `borghei/Claude-Skills` → `legal/`: `contract-review`, `nda-triage`, `legal-risk-assessment`, `privacy-compliance`
- `docx` — `anthropics/skills`
- `sql-queries` — `phuryn/pm-skills`

### 8.11 Security (Tier 2)
- Claude-Red — `SnailSploit/claude-red` — 78 offensive skills
- security-audit-skill — `cloudflare/security-audit-skill` — defensive audit

### 8.12 Video & Writing (Tier 2)
- OpenMontage — `OpenMontageInc/OpenMontage` — 12 pipelines
- Hyperframes — `heygen-com/hyperframes` — HTML scenes → MP4
- Humanizer — `blader/humanizer` — 29 AI patterns
- ADHD — `ayghri/i-have-adhd` — short output
- PPT Master — `hugohe3/ppt-master` — source → editable pptx
- Diagram Design — `cathrynlavery/diagram-design` — editorial diagrams
- archify — `tt-a1i/archify` — interactive HTML diagrams

---

## 9. Paid vs Self-Host Decision Rule

For every Tier 3 tool, decide in this order:

1. **Data sensitivity?** PII, legal, financial, customer data → **self-host**.
2. **Team size?** <3 users and <20 objects/mo → **cloud** (unless #1 applies).
3. **Cost?** SaaS > $50/mo → **self-host**.
4. **Lock-in?** Proprietary format → **self-host**.
5. **Default:** **self-host** for anything the team will use >6 months.

Log the decision:
```

tool: nocodb
decision: self-host
reason: PII + >6 months
deploy: docker compose -f nocodb/docker-compose.yml

```

---

## 10. Anti-Slop Contract (MUST run on every deliverable)

Before returning ANY deliverable, the agent MUST pass all applicable gates:

### 10.1 Code gates
- [ ] No unused imports or dead code
- [ ] No commented-out code left in
- [ ] No `console.log` in production paths
- [ ] No `any` types unless justified
- [ ] No copy-pasted blocks >10 lines
- [ ] Tests exist for the happy path AND one failure path

### 10.2 UI gates (if UI involved)
- [ ] All 12 states defined: default, hover, focus-visible, active, disabled, loading, skeleton, empty, error, success, offline, reduced-motion
- [ ] `prefers-reduced-motion` handled
- [ ] Focus visible on every interactive element
- [ ] No layout shift on loading → loaded
- [ ] No purple gradient unless brand says so
- [ ] No emoji as UI labels
- [ ] No stock "AI look" (glows, sparkles, glassmorphism default)

### 10.3 Writing gates (if prose involved)
- [ ] No banned words: delve, unlock, leverage, robust, harness, showcase, vibrant, pivotal, intricate, tapestry, landscape, realm, navigate (figurative), foster, underscore, crucial, essential, paramount
- [ ] No em-dash overuse
- [ ] No rule-of-three default
- [ ] No bold bullet titles
- [ ] No "In today's fast-paced world" openers

### 10.4 Design gates (if design involved)
- [ ] One aesthetic direction declared (not three)
- [ ] Palette chosen, not defaulted
- [ ] Type scale defined, not defaulted
- [ ] Motion budget declared (durations, easing)
- [ ] Contrast passes WCAG AA

**If any gate fails:** fix it. Do not return the deliverable with a note saying "this could be improved." Fix it or refuse.

---

## 11. Enforcement Rules (MUST / NEVER)

**MUST:**
- MUST install Tier 0 before any other action.
- MUST declare Tier 1 picks in `/.agent/stack.lock.md`.
- MUST use the Routing Table (§5) for every task.
- MUST run §10 before returning any deliverable.
- MUST log the paid vs self-host decision for every Tier 3 tool.
- MUST state which row of §5 the task mapped to.
- MUST refuse if the task has no routing row.

**NEVER:**
- NEVER install two Tier 1 skills in the same slot.
- NEVER combine two skills from §4 (Conflict Matrix).
- NEVER invoke a Tier 2 skill without naming the task it serves.
- NEVER invent a skill or repo name.
- NEVER search the web for "best skill for X" — §5 is the answer.
- NEVER ship a deliverable that fails §10.
- NEVER skip Tier 0 because "it's a small task."

---

## 12. Execution flow (every task)

```

1. Read task.
2. Match task to Routing Table (§5).
3. If no match → stop, ask user.
4. Check stack.lock.md for current Tier 1 picks.
5. If a required slot is empty → install one skill, log it.
6. Check Conflict Matrix (§4) for the combo.
7. If conflict → resolve per §4, log resolution.
8. Install any Tier 2 skills the row calls for.
9. Execute.
10. Run Anti-Slop Contract (§10).
11. If any gate fails → fix, re-run §10.
12. Return deliverable + log (routing row, Tier 1 picks, Tier 2 used, Tier 3 decisions).

```

**Done.** The agent that follows this file ships fast, consistent, and slop-free — without searching, without mixing, without improvising.
```

---

How to deploy it:

```bash
mkdir -p ~/.claude/skills/production-stack-router
# paste the block above into:
# ~/.claude/skills/production-stack-router/SKILL.md
```

What this gives you that the previous master file didn't:

Problem Solution in this file
"Which skill should I use?" §5 Routing Table — execute the row, don't search
"I installed two design skills and they fight" §3 Slot Locks + §4 Conflict Matrix — one per slot, never two
"I don't know if I should self-host or pay" §6 + §9 — explicit decision rule per tool
"It works but looks like AI slop" §10 Anti-Slop Contract — 4 gate groups, must pass
"The agent keeps proposing alternatives" §11 Enforcement — MUST use routing row, NEVER search
"I lost track of what's installed" §3 stack.lock.md — single source of truth
