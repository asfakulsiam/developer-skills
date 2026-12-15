What's actually missing

Everything so far is theoretical. No file has been executed end-to-end. The single most valuable next step is to prove the stack works — not add another catalog.

Ranked by value

# Deliverable Why Effort
1 End-to-end demo — scaffold one tiny app, run the router, hit every gate, deploy Only proof the stack works. If it doesn't, everything above needs fixing 30 min
2 4 AGENTS.md per project type (MVP / agency / enterprise / content) Mentioned twice, never written. Each one pre-fills stack.lock.md + enables the exact Tier-2 skills that project needs 10 min
3 Human cheat sheet — one page: "want X? run Y" The agent can read the router. You can't, at a glance. You need a 1-page index for yourself 5 min
4 Backup + restore + upgrade scripts for the Docker stack Production ops. Without this, self-hosting is a liability, not a benefit 15 min
5 First-30-minutes guide — 5 exact commands from blank machine to working stack Onboarding. Right now nobody can re-run this from zero 5 min

My recommendation: #1 first

Why: if the demo fails, we find out now — not after 3 more files. Every file we wrote (install-stack, verify, slop-check, docker-compose) is untested against reality. The demo is the cheapest way to catch bugs.

What "the demo" is — concrete:

1. A fresh folder, empty git repo.
2. Run scripts/install-stack.sh → confirm it detects your agent, installs Tier 0+1, logs skips.
3. Run scripts/verify-stack.sh → confirm it exits 0.
4. Drop the AGENTS.md (MVP variant).
5. Ask the agent: "build a todo app with the router" — the router picks workflow=superpowers, design=ui-ux-pro-max, anti_slop_design=impeccable, anti_slop_writing=anti-ai-writing.
6. Agent scaffolds Next.js + Tailwind.
7. Agent hits the 12-state contract (button/input/list/modal/toast — every state).
8. Run scripts/slop-check.sh → confirm prose gate, eslint gate, UI-states gate all pass (or catch what broke).
9. ./start.sh core → confirm NocoDB, Umami, Formbricks, Listmonk, Stirling-PDF, Documenso all come up.
10. Run the post-launch checklist → robots.txt, GSC sitemap, Clarity, PageSpeed.

Output of the demo: a demo/ folder + a DEMO_REPORT.md that says what worked, what broke, what needs patching. Any of our 20+ files that has a bug gets fixed in that report.

What to say

· "demo" → I write the end-to-end test plan (numbered steps, expected outputs, pass/fail criteria) so you run it in one sitting and report back.
· "templates" → I write the 4 AGENTS.md + stack.lock.md per project type.
· "cheat sheet" → I write the one-page human index.
· "ops" → I write backup/restore/upgrade.
· "all of it" → I write 2–5 in that order, one at a time.

demo first. Prove it works, then build the scaffolding around what's proven.

