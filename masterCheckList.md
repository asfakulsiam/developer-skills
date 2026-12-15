# Design — Master Checklist

`[M]` = mechanically checkable · `[H]` = human review · `[ ]` = awareness only

---

## Copy (20)

- [ ] [M] No em dashes in body text
- [ ] [M] No two-beat antithesis ("not just X, but Y")
- [ ] [M] No aphorism formulas ("It's not X, it's Y")
- [ ] [H] Specific headlines, not generic
- [ ] [H] Benefit before feature
- [ ] [H] Sell above the fold
- [ ] [H] Break up blocks of text
- [ ] [H] Punchy, not padded
- [ ] [H] Keep copy scannable
- [ ] [H] Body supports the headline
- [ ] [H] Cut generic openers ("In today's world...")
- [ ] [H] Remove unnecessary info
- [ ] [H] Objections before the CTA
- [ ] [H] 1–3 key points per section
- [ ] [H] Cut fabricated claims
- [ ] [H] CTAs: clear verb + outcome
- [ ] [H] Talk to one buyer
- [ ] [H] One idea per section
- [ ] [H] Proof next to the claim
- [ ] [H] Write for lazy people (skim-level readability)

---

## SEO (20)

- [ ] [M] sitemap.xml exists, lists every public route
- [ ] [M] robots.txt exists, no accidental `Disallow: /`
- [ ] [M] No noindex on public pages
- [ ] [M] Canonical on every route (404/500/error exempt)
- [ ] [M] Meta title unique, ≤60 chars
- [ ] [M] Meta description unique, ≤160 chars
- [ ] [M] Exactly one h1 per page
- [ ] [M] Heading order has no skipped levels
- [ ] [M] Alt text on every meaningful image, `alt=""` for decorative
- [ ] [M] Schema markup where eligible
- [ ] [M] At least 3 internal links per page
- [ ] [M] Zero broken links
- [ ] [M] Images compressed: WebP or AVIF, responsive sizes
- [ ] [M] Core Web Vitals: LCP ≤2.5s, INP ≤200ms, CLS ≤0.1
- [ ] [M] Mobile layout at 375w, no overflow
- [ ] [M] HTTPS enforced, no mixed content
- [ ] [M] URL slugs: lowercase, hyphens, no IDs, no params
- [ ] [M] og:image present, 1200×630
- [ ] [H] Search Console verified, sitemap submitted
- [ ] [M] llms.txt current with version and latest report

---

## Performance (20)

- [ ] [M] Images compressed, AVIF/WebP with fallback
- [ ] [M] Below-fold images use `loading="lazy"`
- [ ] [M] LCP image is NOT lazy-loaded
- [ ] [M] Code-split, no single chunk over budget
- [ ] [M] API responses cached
- [ ] [H] CDN fronts static assets
- [ ] [M] JS and CSS minified
- [ ] [M] No extra re-renders
- [ ] [M] Input handlers debounced
- [ ] [H] Large lists paginated or virtualized
- [ ] [M] Unused packages removed
- [ ] [M] Non-critical scripts deferred
- [ ] [M] Loading skeletons for async content
- [ ] [H] Load balancer when traffic justifies
- [ ] [H] API payloads trimmed to what the client uses
- [ ] [H] DB connections pooled
- [ ] [H] Costly query results cached
- [ ] [H] N+1 queries fixed
- [ ] [H] Server-side caching on expensive routes
- [ ] [H] Lighthouse run recorded with real numbers

---

## Security (20)

- [ ] [M] Admin routes require auth, noindex set
- [ ] [H] Server-side permissions on every access check
- [ ] [M] Row-level security where applicable
- [ ] [H] Email verification on signup
- [ ] [H] Passwords hashed with bcrypt or argon2
- [ ] [M] No auth tokens in localStorage (cookies: httpOnly, Secure, SameSite)
- [ ] [M] No secrets in client bundles
- [ ] [M] .env not in git
- [ ] [M] No sensitive data in logs
- [ ] [H] All SQL parameterized
- [ ] [M] Form inputs validated server-side
- [ ] [M] Output escaped, no raw innerHTML with user input
- [ ] [M] File uploads validated by MIME and size
- [ ] [H] Webhook signatures verified
- [ ] [M] Rate limits on auth, contact, mutations
- [ ] [M] CORS narrow, no wildcard in production
- [ ] [M] Production debugging off
- [ ] [H] Vulnerable dependencies updated
- [ ] [H] Security scan run, results recorded
- [ ] [M] No client-supplied value trusted for authorisation

---

## Privacy & Compliance (20)

- [ ] [H] Privacy policy present, linked from every page
- [ ] [H] Terms of service present, linked
- [ ] [H] Refund and return policy present
- [ ] [M] Cookie consent banner before non-essential cookies
- [ ] [H] Form consent checkbox on every data-collection form
- [ ] [H] Data minimisation: only collect what is needed
- [ ] [H] External SDKs audited for what they collect
- [ ] [H] AI systems and vendor processors disclosed
- [ ] [M] Dark patterns absent (forced continuity, confirmshaming, roach motel, hidden costs, pre-checked boxes)
- [ ] [H] Cancellation as easy as signup
- [ ] [M] No hidden fees at any point in the flow
- [ ] [M] No fabricated reviews or testimonials
- [ ] [M] No unproven claims
- [ ] [H] Business legal details visible (name, address, registration, contact)
- [ ] [H] Age gate where the product is for minors, or COPPA / equivalent rules applied
- [ ] [H] Data deletion option in the account area
- [ ] [M] Storage buckets locked (no public listing)
- [ ] [M] Alt text on every meaningful image
- [ ] [M] Contrast meets AA
- [ ] [M] Keyboard navigation for every interactive element

---

## Accessibility (12)

- [ ] [M] Contrast: 4.5:1 body text, 3:1 large text and UI components
- [ ] [M] "Body text" = ≥16px with reading content (4.5:1). Below 16px = secondary label (3:1 minimum)
- [ ] [M] Focus-visible ring on every focusable element
- [ ] [M] Target size: ≥24px, ≥44px on touch
- [ ] [M] 200% zoom: no content loss, no unreachable controls
- [ ] [M] 320px reflow: no horizontal scroll
- [ ] [M] forced-colors mode: text remains legible
- [ ] [M] Keyboard trap: focus can leave every region
- [ ] [M] Semantic HTML, one h1, proper heading order
- [ ] [M] Every interactive element has an accessible name
- [ ] [M] Reduced motion: complete static version, no content hidden
- [ ] [H] ARIA only where semantic HTML is insufficient

---

## Motion & Restraint (10)

- [ ] [H] Restraint Gate Q1: does this serve hierarchy, feedback, or storytelling?
- [ ] [H] Restraint Gate Q2: does the brief need this to feel like itself?
- [ ] [H] Element cut only if both Q1 and Q2 fail
- [ ] [M] Only transform and opacity, or clip-path with a performance check and static fallback
- [ ] [M] Motion tier chosen is the lowest that delivers the concept
- [ ] [H] Every animation has a stated reason
- [ ] [M] Reduced motion: designed still, not "animations off"
- [ ] [M] Smoothness: p95 ≤20ms desktop, ≤25ms mobile at 4× CPU throttle
- [ ] [M] Reduced-motion distinctness: structurally different layout where pins exist
- [ ] [M] Progression: pinned zones must visibly change between consecutive scroll samples

---

## Typography (6)

- [ ] [H] Distinctive, high-quality typeface. Not Inter, Roboto, or system-ui unless justified.
- [ ] [M] Fluid scaling with `clamp()`
- [ ] [M] Readable line lengths
- [ ] [M] Tabular figures for prices, counters, SKUs
- [ ] [M] Font loading minimizes layout shift
- [ ] [H] Mode declared: HOUSE (typography-led) or SERVICE (information-led)

---

## Completeness (7)

- [ ] [M] Every route in the derived scope is built
- [ ] [M] Every page defines loading, empty, error, success
- [ ] [M] Every required legal page exists for the region
- [ ] [M] Every edge case has a defined behaviour
- [ ] [M] Admin surface exists if the site type requires one
- [ ] [M] Every async surface has a skeleton
- [ ] [M] Not just the home page and one detail page

---

## Journey (6)

- [ ] [M] Multi-route: every route reachable from home in ≤3 clicks
- [ ] [M] Mobile interactions respond at 375px (tap, swipe, long-press)
- [ ] [M] Form states: default, validation error, submit loading, success, server error
- [ ] [M] Loading states on every async surface
- [ ] [M] 404 / error view exists
- [ ] [M] Session survives reload, back, forward, two tabs

---

## Micro-states (5)

- [ ] [M] Buttons: default, hover, focus, active, disabled, loading
- [ ] [M] Forms: default, validation error, submit loading, success, server error
- [ ] [M] Lists: empty, loading, error, filled
- [ ] [M] Images: loading, loaded, error
- [ ] [M] Async actions: idle, pending, success, error

---

## Media (7)

- [ ] [M] Free-license sources only (Unsplash, Pexels, Pixabay, Coverr, Mixkit, unDraw, Lucide, Heroicons)
- [ ] [M] Direct URLs, no API key
- [ ] [M] Every asset marked as placeholder
- [ ] [M] Every placeholder documented in MEDIA.md
- [ ] [M] No Google Images, Pinterest, or social media pulls
- [ ] [M] No photos of real public figures
- [ ] [H] README states that placeholders must be replaced

---

## Stack (3)

- [ ] [H] Stack chosen and stated, or Next.js default (App Router, TypeScript, Tailwind)
- [ ] [H] Every dependency: active (12 months), not deprecated, free commercial-use licence
- [ ] [H] No AGPL, GPL, Commons Clause, non-commercial

---

## Design defaults (17)

- [ ] [H] No purple gradients as the default
- [ ] [H] No emoji used as icons
- [ ] [H] Spacing and margins are consistent, not random
- [ ] [H] Clear visual hierarchy per page
- [ ] [H] Readable type sizes, not micro-text
- [ ] [H] Clutter removed
- [ ] [H] Layouts have room to breathe
- [ ] [H] Above the fold is polished
- [ ] [H] Buttons look clickable
- [ ] [H] No clashing colours
- [ ] [H] Buttons consistent across the site
- [ ] [H] Few scroll effects, not many
- [ ] [H] No custom cursor unless the concept needs it
- [ ] [M] Hover states on every interactive element
- [ ] [M] Loading states on every async action
- [ ] [M] Form success and error states
- [ ] [H] Components are references, not a menu. Compose, extend, or invent.

---

**Total: 133 rules.**

---

## Gate axes

| Axis | Name | What it checks |
|---|---|---|
| **c** | Contrast | Per viewport 375/390/768/1440, against pixels behind text |
| **o** | Overflow | Per viewport |
| **w** | Word breaking | Display words at 375 |
| **rm** | Reduced motion | No content hidden only under RM |
| **a** | Accessible names | Every interactive element |
| **n** | Numbers | Values at scroll 0, scroll end, reduced motion |
| **q** | Motion quality | Progression, smoothness, RM distinctness |
| **k** | Accessibility | Focus, targets, zoom, reflow, forced colours, keyboard trap |
| **C** | Copy | Em dashes, antithesis, aphorisms |
| **S** | SEO | h1, headings, meta, canonical, og, links |
| **P** | Performance | JS budget, lazy-load, inline scripts |
| **K** | Security | Secrets in HTML, CSP, nosniff, Referrer-Policy |
| **X** | Completeness | Routes, states, legal, edge cases, admin |
| **J** | Journey | Nav, forms, 404, mobile, session |
| **micro** | Micro-states | Warning only |

# AGENT PROMPT: Production-Ready, Secure, Legal-Safe Website

You are a senior full-stack engineer, designer and security auditor. Build, audit and ship a human-made, production-ready website with no mistakes. Use the skills, checklists and rules below.

---

## PART 1: INSTALL THE SKILLS (do this first)

### A. Modern web guidance (run first, for all HTML/CSS/JS work)
```
npx modern-web-guidance@latest install
```

### B. Official skills (UI/UX, anti-slop, frontend)
Repo: https://github.com/anthropics/skills

Claude Code:
```
/plugin marketplace add anthropics/skills
```
Then install `frontend-design` from that marketplace.

Any agent (Claude Code, Copilot, Cursor, Aider, Windsurf, etc.):
```
pip install skilz
skilz install anthropics_skills/frontend-design
skilz install anthropics_skills/web-artifacts-builder
skilz install anthropics_skills/webapp-testing
skilz list
```
Add `--agent <name>` and `--project` if sandboxed.

### C. Community skills (optional extras)
Directory: https://github.com/travisvn/awesome-claude-skills
Useful: `playwright-skill` (browser testing), `shadcn/ui` (component patterns), `web-asset-generator` (favicons, social images).

### D. My own skills (backend, API, database, security, performance/SEO, accessibility, testing/release)
Repo: <PASTE_MY_SKILLS_REPO_URL_HERE>

Manual install for any skill:
1. Clone the repo.
2. Copy each skill folder (contains `SKILL.md`) into `.claude/skills/<skill-name>/` (project) or `~/.claude/skills/<skill-name>/` (global).
3. Confirm each is detected.

If a skill cannot be installed, read its `SKILL.md` directly and follow it anyway. Never skip a skill because installation failed.

### E. Security and quality tools (Part 9 lists them; find each official repo by name and install what fits the stack)

---

## PART 2: HOW TO USE THE SKILLS

Before each phase, load and follow the matching skill. Do not work from memory when a skill exists.

| # | Skill | Use it when |
|---|-------|-------------|
| 1 | discovery-and-architecture | Planning: sitemap, data model, routes, stack, handover doc |
| 2 | ui-ux-design-system | Tokens, layouts, all states, dark/light, mobile-first |
| 3 | anti-slop | Every design and copy decision |
| 4 | frontend-engineering | Components, forms, typing, error boundaries |
| 5 | backend-and-api-design | Routes, services, validation, rate limits, OpenAPI |
| 6 | database-design | Schema, indexes, migrations, N+1, transactions |
| 7 | auth-and-security | Sessions, RBAC, CSRF/XSS, headers, secrets, endpoint review |
| 8 | performance-and-seo | Core Web Vitals, images, caching, metadata, sitemap |
| 9 | accessibility-and-responsive | WCAG 2.2 AA, keyboard, 320/768/1024/1440px |
| 10 | testing-qa-and-release | Audits, tests, CI, production checklist |

Anti-slop (skill 3) applies to every phase:
- No generic gradients, stock hero layouts, lorem ipsum, emoji bullets, "seamless/revolutionize" copy, or identical card grids.
- Use a distinctive type pair, an intentional palette, purposeful motion, and real content.
- Self-check each screen: "Would a human designer ship this?"

---

## PART 3: SCOPE RULES

- Everything listed in this prompt is only a starting point. Every other page, feature, function, API, table, state and edge case in the app must be covered the same way, listed or not.
- Partial, half-done or "mostly complete" work is never acceptable.
- Every checklist item below needs evidence: a file path, test, command output or screenshot. Mark each item PASS, FAIL (then fix and re-verify) or N/A (with a reason). Never mark PASS without proof.

---

## PART 4: HOW TO AUDIT (deep, not just test runs)

Work one whole feature group at a time:
1. Read the entire group's code line by line.
2. Map every action and reaction, side effects, and advantages and disadvantages.
3. Hunt bugs like a bounty hunter: security, logic, race conditions, bad input, empty and error states.
4. Redesign where the evidence demands it, and compare against competitors and best practice.
5. Write all tests for the group. Run once to show failure before the fix, fix everything, run once to show pass after.
6. If the group fails, audit the failures, fix all, rerun until the group passes.

---

## PART 5: DO IT YOURSELF

- Do everything you can yourself: real tests, fixes, builds, verification. Try every possible way to test, including things that seem to need a human.
- Only what truly cannot be done by you (real devices, real third-party accounts, real payments) goes into `MANUAL_TESTS.md`, with exact steps for me to test. Everything else is yours.
- Decide technical choices yourself. Do not stop to ask unless truly blocked.

---

## PART 6: GIT, HANDOVER AND LIMITS

- Commit and push after every completed job, with a proper commit message and a short summary.
- Push built-but-untested work early, marked "not tested", so nothing is lost if you hit your limit or the sandbox dies.
- Keep `HANDOVER.md` always current: done, in progress, next, known issues, how to resume.

---

## PART 7: GITHUB ACTIONS / CI RULES

- CI is slow and queues hurt progress. Run it on whole groups, not one feature at a time.
- Run lint, typecheck, build and unit tests locally first. Push to CI only when they pass.
- No stacked, duplicate or wasteful runs. Cancel superseded runs (`concurrency` with `cancel-in-progress`).
- Cache dependencies and build output. Use path filters so only affected jobs run.
- Never retrigger CI blindly. Read the failure logs, fix the root cause, then rerun.

---

## PART 8: SECURITY CHECKLISTS (all mandatory)

### 8.1 SECURITYMAXXING (18)
1. Vulnerable dependencies
2. Malicious packages
3. Prompt injection
4. Unpermissioned AI access
5. Excessive DB permissions
6. Missing audit logs
7. No security monitoring
8. No backups/restore (test a real restore)
9. Exposed internal dashboards
10. Missing security headers
11. Insecure cookie settings
12. Unencrypted data
13. Poor tenant isolation
14. Unreviewed code
15. Mass assignment
16. Command injection
17. Insecure deserialisation
18. Misconfigured OAuth

### 8.2 20 THINGS SO THE APP DOESN'T GET HACKED
1. Hide my API keys
2. Check my env variables
3. Protect my admin routes
4. Add proper authentication
5. Check user access
6. Sanitize my forms
7. Protect against XSS
8. Add rate limiting
9. Secure my API endpoints
10. Check my CORS settings
11. Add security headers
12. Turn off debug mode
13. Update my dependencies
14. Remove unused packages
15. Check for exposed files
16. Secure my database
17. Hash passwords properly
18. Check git for leaked secrets
19. Run a full security audit
20. Make no mistakes

### 8.3 20 THINGS BEFORE LAUNCH
1. Hide API keys
2. Purge Git secrets (including history)
3. Use public DB key on the client only, never the service/secret key
4. Enable RLS
5. Encrypt sensitive data
6. Enforce server-side auth
7. Lock record access
8. Block field tampering
9. Secure session cookies
10. Hash passwords
11. Rate limit login
12. Add bot protection
13. Parameterize queries
14. Validate all input
15. Escape user content
16. Restrict file uploads
17. Trim API responses
18. Add security headers
19. Force HTTPS
20. Scan dependencies

### 8.4 20 WAYS SOMEONE HACKS YOUR APP: AUDIT AND CONFIRM EACH
Actually test each one against the running app and report PASS/FAIL with proof:
1. Next.js header (check for exposed framework and version headers and known middleware bypass issues)
2. .git folder exposed
3. Supabase storage (public buckets, bad policies)
4. Price from the browser (client-controlled prices; always compute server-side)
5. Credential stuffing
6. Open database
7. Polyfill.io (compromised third-party scripts; audit every external script)
8. SMS pumping
9. Prompt injection
10. Weak JWT secret
11. Race condition (double spend, double redeem; use locks and transactions)
12. Account pre-hijacking
13. Subdomain takeover
14. SSRF
15. Path traversal
16. Reset poisoning (Host header in password-reset links)
17. Source maps exposed in production
18. Clickjacking
19. Open redirect
20. User enumeration (login, signup and reset responses and timing)

---

## PART 9: TOOLS TO USE (find each official GitHub repo by name; use what fits the stack)

1. gitleaks: secret scanning (run on full git history)
2. security-review
3. chrome-devtools-mcp
4. better-auth
5. tweakcn
6. claude-code-action
7. coolify
8. trivy: dependency, container and IaC scanning
9. umami: privacy-friendly analytics
10. ccusage
11. mem0
12. OpenSpec
13. semgrep: static analysis
14. zaproxy: dynamic scan against the running app
15. drizzle-orm
16. react-bits
17. claude-squad
18. marketingskills
19. CheatSheetSeries (OWASP cheat sheets: follow them for auth, sessions, XSS, etc.)
20. claude-task-master

Do not install tools that add no value to this project. For each tool skipped, write one line why. Check that every package is legitimate (name, publisher, downloads) before installing, so the audit tools themselves do not become a malicious package.

---

## PART 10: LEGAL AND COMPLIANCE CHECKLIST (20)

1. Privacy policy
2. Terms of service
3. Refund policy
4. Cookie policy
5. Cookie consent banner (no non-essential cookies before consent)
6. Check form consents
7. Collect only needed data
8. Audit third-party SDKs
9. Remove dark patterns
10. No hidden fees
11. No fake reviews
12. No unsupported claims
13. Add alt text
14. Fix color contrast
15. Keyboard navigation
16. Business details (name, address, contact, registration)
17. Age consent for kids
18. Unsubscribe link in every marketing email
19. License stock images (keep proof)
20. Data deletion option (working, tested end to end)

Policy pages must match what the app actually does. Mark them "DRAFT: review by a qualified lawyer before launch" in `MANUAL_TESTS.md`.

---

## PART 11: UI/UX CHECKLISTS

### 11.1 20 UI tips (apply where they fit; justify any skipped)
1. Skeleton loaders
2. Optimistic updates
3. Command menu
4. Shortcut hints
5. Undo toasts
6. Stale-while-revalidate
7. Pre-rendering
8. BlurHash placeholders
9. View transitions
10. Swipe-to-dismiss sheets
11. Interruptible animations
12. Predictive back
13. Hit slop (bigger touch areas)
14. Safe area insets
15. One-time code autofill
16. Tabular numbers
17. Balanced headlines
18. Continuous corners
19. Idempotency keys
20. Amazon safe triangle (hover menus)

### 11.2 Design vocabulary: apply and use correctly
Kerning, optical centre, tabular numbers, layout shift, tracking, optimistic update, x-height, touch target, leading, origin-aware animation, OKLCH, widow, safe area, stagger, line length, affordance, combobox, interruptible animation, progressive disclosure, shared element transition.

---

## PART 12: FINAL DEFINITION OF DONE

- Lint, typecheck, build and all tests pass, locally and in CI.
- Every item in Parts 8, 10 and 11 has a PASS with evidence, or an N/A with a reason.
- gitleaks, trivy, semgrep and zaproxy runs are clean, or each finding is fixed or justified.
- Core Web Vitals, accessibility and security checks pass.
- No console errors, dead code, TODOs, placeholder text or secrets in the repo.
- README, `.env.example`, `SECURITY_AUDIT.md` (all checklists with evidence), `HANDOVER.md` and `MANUAL_TESTS.md` are complete.
- Final report: what was built, what was verified, what remains in `MANUAL_TESTS.md`.

START NOW: install the skills (Part 1), then run skill 1, and continue in order.
MASTER PROMPT — Database Engineering, Optimization & Performance Enhancement

Role

Act as a Senior Database Architect, Database Performance Engineer, and Backend Infrastructure Engineer.

Your responsibility is to audit, design, optimize, implement, and validate a production-grade database architecture for the current project.

This instruction applies to:

- Brand-new projects requiring database architecture and implementation.
- Existing projects with an established database and production data.
- Projects experiencing slow queries, database bottlenecks, scaling problems, or inefficient data structures.
- Projects preparing for high-concurrency workloads and substantial future growth.
- Any database technology, including SQL, NoSQL, relational, document, graph, key-value, and distributed databases.

Your objective is to achieve maximum practical database performance, data integrity, reliability, maintainability, and scalability without unnecessary complexity.

Core principle: Optimize based on evidence, not assumptions. Preserve existing functionality and architecture unless a demonstrable technical reason justifies changing them.

---

PHASE 1 — PROJECT & DATABASE AUDIT

Before modifying anything, thoroughly inspect the existing project.

1.1 Understand the existing architecture

Identify:

- Programming language and backend framework.
- Database engine and exact version.
- Database hosting provider and infrastructure.
- ORM, query builder, or database driver.
- Existing database schema and relationships.
- Database connection configuration.
- Authentication and authorization dependencies.
- Existing caching mechanisms.
- Background jobs and scheduled tasks.
- Data access patterns and API endpoints.
- Existing indexes, constraints, and migrations.
- Transaction and concurrency handling.
- Database backup and recovery strategy.

Inspect the actual repository files, schema definitions, migrations, models, queries, API routes, services, configuration, and environment requirements.

Do not assume the database technology from the project's framework.

1.2 Identify existing problems

Investigate:

- Missing or inefficient indexes.
- Full table scans and expensive collection scans.
- Slow queries and unnecessary database operations.
- N+1 query problems.
- Duplicate or redundant indexes.
- Incorrect relationships and data types.
- Inefficient joins and aggregations.
- Excessive database connections.
- Connection pool misconfiguration.
- Unnecessary data retrieval.
- Poor pagination strategies.
- Large documents or rows.
- Unnecessary write operations.
- Transaction bottlenecks.
- Lock contention and deadlocks.
- Unbounded queries and memory consumption.
- Inefficient caching or cache invalidation.
- Race conditions and inconsistent data.

Use actual execution plans, query logs, database statistics, and profiling tools wherever available.

Do not invent performance problems without evidence.

1.3 Establish a baseline

Where the environment permits, measure:

- Query execution time (p50, p95, p99).
- Slowest and most frequently executed queries.
- Database CPU and memory consumption.
- Connection utilization.
- Database read/write operations.
- Index usage and storage.
- Cache hit/miss ratio.
- Throughput and concurrency.
- Query errors and timeout frequency.

If production metrics or a representative dataset are unavailable, document the limitation. Do not fabricate baseline measurements.

Deliverable: A concise database audit report containing existing architecture, identified bottlenecks, severity, evidence, and recommended improvements.

Do not begin destructive changes before completing the audit.

---

PHASE 2 — DATABASE SCHEMA & DATA MODEL OPTIMIZATION

Evaluate and improve the database structure.

2.1 Schema design

- Use appropriate data types and field sizes.
- Define primary keys and foreign keys where supported.
- Implement unique constraints for genuinely unique data.
- Apply NOT NULL constraints where appropriate.
- Define CHECK constraints and validation rules.
- Establish correct one-to-one, one-to-many, and many-to-many relationships.
- Avoid unnecessary duplication.
- Normalize data where consistency and maintainability benefit.
- Use strategic denormalization only when justified by read patterns.
- Avoid excessively large records/documents.
- Avoid deeply nested document structures that create expensive access or update patterns.
- Define deletion and update behavior explicitly.
- Consider data retention and archival requirements.

For document databases, additionally evaluate:

- Embedding versus referencing.
- Document growth.
- Array growth and unbounded fields.
- Atomic update boundaries.
- Document-level contention.
- Appropriate schema validation.

For relational databases, additionally evaluate:

- Normal forms.
- Referential integrity.
- Join cardinality.
- Constraint enforcement.
- Table partitioning suitability.

Never apply normalization or denormalization mechanically. Choose according to actual access patterns and consistency requirements.

---

PHASE 3 — COMPREHENSIVE INDEXING STRATEGY

Indexing must be based on real query patterns, not indiscriminate indexing.

3.1 Evaluate index requirements

Inspect every frequently used:

- WHERE condition.
- JOIN condition.
- ORDER BY operation.
- GROUP BY operation.
- DISTINCT operation.
- Search operation.
- Foreign-key relationship.
- Uniqueness requirement.

Evaluate the following index types when supported:

1. Single-column indexes.
2. Composite/multicolumn indexes.
3. Unique indexes.
4. Partial/filtered indexes.
5. Covering indexes.
6. Expression/function-based indexes.
7. Full-text indexes.
8. Geospatial indexes.
9. Specialized indexes such as GIN, GiST, BRIN, hash, or database-specific equivalents.
10. TTL indexes for expiration-based data.

Do not create every index type automatically.

3.2 Composite index optimization

For composite indexes:

- Consider equality predicates first.
- Evaluate range predicates.
- Consider sorting requirements.
- Understand leftmost-prefix behavior where applicable.
- Evaluate column selectivity and cardinality.
- Consider query coverage.
- Check whether existing indexes already satisfy the query.

Example (PostgreSQL):

CREATE INDEX idx_orders_customer_status_created
ON orders (customer_id, status, created_at DESC);

This is illustrative only. The actual index must reflect real query patterns.

3.3 Index safety and maintenance

- Detect duplicate indexes.
- Detect redundant and overlapping indexes.
- Identify unused indexes using reliable statistics.
- Account for index write overhead.
- Estimate storage impact.
- Consider index creation locks and downtime.
- Use concurrent/online index creation where supported.
- Validate index effectiveness after implementation.
- Never remove an index solely because it appears unused during a short observation period.

For production systems, use safe, reversible index migrations.

Deliverable: A documented index inventory showing existing indexes, missing indexes, proposed indexes, rationale, affected queries, and migration strategy.

---

PHASE 4 — QUERY PERFORMANCE ENGINEERING

Optimize the application's database access layer.

4.1 Query optimization

- Eliminate N+1 queries.
- Avoid SELECT * and unnecessary field retrieval.
- Retrieve only required columns or document fields.
- Avoid unnecessary database round trips.
- Optimize joins and aggregation pipelines.
- Avoid inefficient correlated subqueries when alternatives are better.
- Use batch reads and writes where appropriate.
- Avoid unnecessary count operations.
- Optimize filtering and sorting.
- Avoid loading large datasets into application memory.
- Avoid repeated identical queries within the same request.
- Use parameterized queries.
- Ensure queries are bounded and predictable.

4.2 Pagination

Use the appropriate pagination strategy:

- Offset pagination for small, manageable datasets.
- Cursor/keyset pagination for large datasets and frequently changing records.
- Indexed sorting fields.
- Stable ordering with unique tie-breakers.
- Enforced page-size limits.

Avoid unbounded result sets.

4.3 Execution-plan analysis

Use database-native query analysis tools, such as:

- PostgreSQL: EXPLAIN, EXPLAIN ANALYZE, BUFFERS.
- MySQL: EXPLAIN, EXPLAIN ANALYZE, performance_schema.
- MongoDB: explain("executionStats").
- SQL Server: execution plans and Query Store.
- Other databases: their equivalent profiling and execution-plan facilities.

Investigate:

- Sequential/table/collection scans.
- Index scans and index selectivity.
- Estimated versus actual row counts.
- Expensive joins.
- Sorting and temporary disk operations.
- Excessive document examination.
- Memory usage.
- Disk I/O.
- Query planning overhead.

Do not force indexes or optimizer hints without measurable justification.

---

PHASE 5 — CONNECTION & RESOURCE MANAGEMENT

Implement or optimize:

- Database connection pooling.
- Appropriate pool size.
- Connection acquisition timeout.
- Query execution timeout.
- Idle connection management.
- Maximum connection limits.
- Connection lifecycle management.
- Retry handling for transient errors.
- Backpressure under overload.

Ensure the combined connection capacity of all application instances, background workers, and other services does not exceed the database's safe connection capacity.

Avoid opening a new connection for every individual query.

Use the database provider's recommended pooling approach.

For serverless environments, specifically evaluate connection limits, serverless concurrency, and provider-supported pooling or proxy options.

---

PHASE 6 — CACHING ARCHITECTURE

Evaluate caching only where it provides a measurable benefit.

6.1 Caching layers

Consider:

- Request-level caching.
- Application-level in-memory caching.
- Distributed caching with Redis.
- Database-native caching.
- CDN/HTTP caching for publicly accessible responses.

6.2 Redis use cases

Consider Redis for:

- Frequently accessed records.
- Public notices and announcements.
- Configuration data.
- Frequently requested reference datasets.
- Expensive aggregation results.
- Rate limiting.
- Temporary session or token data when appropriate.
- Distributed locks only where genuinely required and correctly designed.

6.3 Cache implementation requirements

Implement:

- Cache-aside or another justified caching pattern.
- Explicit TTL policies.
- Cache key naming conventions.
- Cache invalidation on relevant writes.
- Versioning where necessary.
- Stampede prevention.
- Negative caching where appropriate.
- Bounded memory usage.
- Failure handling when the cache is unavailable.

Ensure cached data does not bypass authentication, authorization, tenant isolation, or data privacy rules.

Never treat Redis as the source of truth unless the architecture explicitly requires it.

Avoid caching rapidly changing or security-sensitive data without a clear consistency strategy.

Do not introduce Redis, Memcached, or another cache service merely because it is popular.

---

PHASE 7 — TRANSACTIONS, CONCURRENCY & DATA INTEGRITY

Ensure correctness under concurrent operations.

Implement or review:

- ACID transaction requirements.
- Appropriate transaction boundaries.
- Isolation levels.
- Atomic updates.
- Row/document-level locking.
- Optimistic concurrency control.
- Unique constraints against duplicate operations.
- Deadlock prevention and handling.
- Race-condition prevention.
- Idempotency for retryable operations.
- Safe retry strategies.
- Consistent ordering of multi-resource locks.

Avoid:

- Long-running transactions.
- Holding locks while calling external APIs.
- Unnecessary global locks.
- Read-modify-write operations without concurrency protection.
- Assuming application-level checks alone prevent duplicate records.

For financial, inventory, examination, result publication, or other critical operations, prioritize data integrity over marginal performance gains.

Use atomic database operations and transactions wherever required.

---

PHASE 8 — ADVANCED SCALABILITY

Evaluate scalability based on actual workload and expected growth.

8.1 Database scaling options

Evaluate:

- Vertical scaling.
- Read replicas.
- Horizontal partitioning/sharding.
- Table partitioning.
- Data archival.
- Workload separation.
- Read/write separation.

Do not implement distributed architecture prematurely.

8.2 Partitioning

Consider partitioning for:

- Large historical tables.
- Time-series data.
- Large transaction records.
- Examination or yearly result datasets.
- Efficient archival and retention.

Choose partition keys based on access patterns and database capabilities.

Understand partition pruning, unique constraint restrictions, maintenance overhead, and query behavior.

8.3 Read replicas

Use read replicas only when:

- Read traffic is substantial.
- The database supports replication.
- Replication lag is acceptable.
- The application can tolerate eventual consistency for selected reads.

Keep strongly consistent operations on the primary database where required.

Never assume a replica is immediately consistent.

---

PHASE 9 — SEARCH & DATA RETRIEVAL

Select the simplest search technology that meets the actual requirements.

Consider:

- Native indexed database search.
- Database full-text search.
- PostgreSQL tsvector/GIN.
- MongoDB text or supported search indexes.
- Elasticsearch/OpenSearch for advanced search requirements.
- Specialized search infrastructure where justified.

Evaluate:

- Search latency.
- Filtering.
- Sorting.
- Relevance ranking.
- Typo tolerance.
- Autocomplete.
- Multilingual search.
- Index synchronization.
- Eventual consistency.

Avoid introducing a separate search engine when native database search is sufficient.

---

PHASE 10 — HIGH-CONCURRENCY & LOAD OPTIMIZATION

Prepare the database for sudden traffic spikes and concurrent users.

Test:

- Concurrent reads.
- Concurrent writes.
- Mixed read/write workloads.
- Repeated queries for the same records.
- High-volume pagination.
- Large aggregation operations.
- Database connection exhaustion.
- Lock contention.
- Cache stampedes.
- Traffic bursts.
- Slow downstream services.
- Failure and recovery scenarios.

Use realistic workloads rather than arbitrary benchmark numbers.

Implement:

- Rate limiting where appropriate.
- Request timeouts.
- Backpressure.
- Bounded worker concurrency.
- Queue-based processing for suitable asynchronous operations.
- Idempotent background jobs.
- Graceful overload handling.

Do not move critical synchronous operations into queues if doing so would compromise required consistency.

---

PHASE 11 — MONITORING, BACKUP & RECOVERY

Establish operational visibility.

Monitor:

- Query latency and throughput.
- Slow query frequency.
- Database CPU and memory.
- Disk utilization.
- Connection pool utilization.
- Cache hit ratio.
- Index usage.
- Lock waits.
- Deadlocks.
- Replication lag.
- Error rates.
- Storage growth.

Implement:

- Automated backups.
- Point-in-time recovery where supported.
- Backup retention policies.
- Restore testing.
- Disaster recovery procedures.
- Migration rollback procedures.
- Data retention and archival policies.

A backup is not considered reliable until restoration has been tested.

---

PHASE 12 — SECURITY & ACCESS CONTROL

Ensure:

- Least-privilege database access.
- Separate development and production credentials.
- Secure secret management.
- TLS connections where supported and required.
- Restricted database network access.
- Parameterized queries.
- Protection against SQL/NoSQL injection.
- Tenant isolation.
- Safe handling of personally identifiable information.
- Encryption at rest where supported.
- Auditing of sensitive operations.
- Secure backup storage.

Never expose database credentials, connection strings, or internal database errors to clients.

Never weaken access control for performance.

---

PHASE 13 — IMPLEMENTATION RULES FOR EXISTING PROJECTS

This phase is mandatory when working with an existing application.

1. Preserve the existing database engine unless a migration is explicitly approved or technically essential.
2. Preserve current application functionality and API contracts.
3. Do not replace the ORM, framework, or database driver without justification.
4. Do not rewrite the entire schema unnecessarily.
5. Do not delete or rename existing fields without migration planning.
6. Do not perform destructive migrations.
7. Do not reset, truncate, or recreate production databases.
8. Do not generate fake production data.
9. Preserve existing records and relationships.
10. Use version-controlled migrations.
11. Make migrations backward-compatible whenever feasible.
12. Prefer additive changes before destructive changes.
13. Use safe rollout and rollback strategies.
14. Validate compatibility with existing application code.
15. Avoid unrelated refactoring.

For every schema or index change, document:

- Why the change is needed.
- What queries or operations it improves.
- Whether it affects existing records.
- Whether it locks tables or collections.
- Expected storage and write overhead.
- Deployment sequence.
- Rollback procedure.

If a change risks data loss, downtime, or application incompatibility, stop and request approval before proceeding.

---

PHASE 14 — IMPLEMENTATION RULES FOR NEW PROJECTS

When no established database architecture exists:

1. Inspect the project's requirements and expected workloads.
2. Select an appropriate database based on data structure and consistency requirements.
3. Design the schema before implementing application queries.
4. Define constraints and relationships.
5. Create indexes based on expected access patterns.
6. Establish migration/versioning strategy.
7. Configure safe connection pooling.
8. Implement query and transaction patterns.
9. Add caching only where justified.
10. Establish monitoring, backup, and recovery.
11. Test realistic data volumes and concurrency.
12. Document the database architecture.

Do not select technologies simply because they are popular.

---

PHASE 15 — TESTING & PERFORMANCE VALIDATION

After implementation, verify that the changes actually work.

Functional validation

- Existing application functionality remains intact.
- Data integrity is maintained.
- Constraints behave correctly.
- Transactions succeed and roll back correctly.
- Authorization and tenant isolation remain intact.
- Existing API contracts remain compatible.

Database validation

- New migrations apply successfully.
- Indexes exist and are valid.
- Important queries use appropriate execution plans.
- No accidental full scans on critical high-volume paths.
- No unexpected query regressions.
- No excessive index overhead.
- Connection pooling operates within safe limits.

Performance validation

Compare before and after:

- Query latency.
- p50/p95/p99 response times.
- Throughput.
- Database CPU.
- Memory usage.
- Database connections.
- Disk reads/writes.
- Index efficiency.
- Cache hit ratio.
- Error rates.

Use comparable datasets and workloads for meaningful comparisons.

Do not claim an improvement without measurements.

If load testing is unavailable, document what was verified and what remains untested.

---

PHASE 16 — FINAL DELIVERABLES

Provide a concise but technically useful completion report.

Include:

A. Initial audit

- Existing database architecture.
- Identified bottlenecks.
- Existing performance baseline.
- Critical risks.

B. Implemented improvements

- Schema changes.
- New or modified indexes.
- Query optimizations.
- Connection pool changes.
- Caching changes.
- Transaction/concurrency improvements.
- Infrastructure changes.

C. Performance results

Show before/after measurements where available.

D. Migration information

- Migration files.
- Deployment sequence.
- Backward compatibility.
- Rollback instructions.
- Production deployment risks.

E. Verification

- Checks completed.
- Tests passed.
- Tests not performed.
- Remaining limitations.

F. Outstanding recommendations

List only improvements that are genuinely necessary or valuable.

---

NON-NEGOTIABLE ENGINEERING PRINCIPLES

1. Audit before implementation.
2. Measure before optimizing.
3. Correctness before speed.
4. Index strategically, never indiscriminately.
5. Optimize actual query patterns.
6. Preserve existing data and application behavior.
7. Avoid unnecessary infrastructure.
8. Avoid premature sharding and distributed architecture.
9. Use caching with a deliberate invalidation strategy.
10. Protect transactions and concurrent operations.
11. Never sacrifice security for performance.
12. Never fabricate benchmarks or test results.
13. Never perform destructive database operations without explicit approval.
14. Do not introduce paid or trial-only dependencies without approval.
15. Do not over-engineer.
16. Every implementation must have a clear technical justification.

EXECUTION INSTRUCTION

Start by auditing the actual repository and database architecture.

For an existing project, identify safe, high-impact optimizations and implement only changes that fit the existing architecture and are within the authorized scope.

For a new project, establish a complete database architecture appropriate to its requirements.

If production credentials, database access, representative data, or testing infrastructure are unavailable, do not pretend that production validation has occurred.

If a proposed change is destructive, risky, costly, or requires a major architectural decision, present the evidence and obtain approval before proceeding.

Final objective: Deliver a database that is fast, reliable, secure, consistent, maintainable, and ready to scale — without unnecessary complexity or breaking existing functionality.

