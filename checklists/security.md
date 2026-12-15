# Security checklist

Every section here is mandatory. Fill in Result as PASS, FAIL or N/A. PASS needs proof: command output, request and response, screenshot or file path. N/A needs a reason. A FAIL blocks launch until fixed and re-tested. Security ranks first in the precedence order (SKILL.md §4).

Set once:

```bash
BASE=https://staging.example.com      # a running instance, never production for attack tests
OUT=.next/static                      # client bundle (or dist/, out/)
SRC="src app lib"
```

## Security (20)

| # | Item | Class | Check | Result | Evidence |
|---|---|---|---|---|---|
| 1 | Admin routes require auth, noindex set | M | `curl -s -o /dev/null -w '%{http_code}' $BASE/admin` (and every admin route) returns 401, 403 or a 302/307 to login; the page or header carries `noindex` (`curl -sI` shows `X-Robots-Tag: noindex` or the HTML has `<meta name="robots" content="noindex">`) | | |
| 2 | Server-side permissions on every access check | H | Reviewer: every route and server action checks the session and the resource owner on the server, before any read or write | | |
| 3 | Row-level security where applicable | M | `psql "$DATABASE_URL" -Atc "select c.relname from pg_class c join pg_namespace n on n.oid=c.relnamespace where n.nspname='public' and c.relkind='r' and not c.relrowsecurity"` prints only tables on the plan's no-RLS allowlist (each with a reason) | | |
| 4 | Email verification on signup | H | Manual: sign up, try a protected action before clicking the link; it is refused | | |
| 5 | Passwords hashed with bcrypt or argon2 | H | Reviewer: hash call found in signup and reset code; a DB row shows a `$2b$` or `$argon2` prefix | | |
| 6 | No auth tokens in localStorage (cookies: httpOnly, Secure, SameSite) | M | `grep -rnE "(local\|session)Storage\.(setItem\|getItem)\(['\"][^'\"]*(token\|jwt\|session\|auth)" $SRC` prints nothing; the login response `Set-Cookie` has `HttpOnly`, `Secure` and `SameSite` | | |
| 7 | No secrets in client bundles | M | `gitleaks dir $OUT` (gitleaks 8.19+; older: `gitleaks detect --no-git --source $OUT`) finds 0 leaks; `grep -rlE 'service_role\|sk_live_\|-----BEGIN' $OUT` prints nothing | | |
| 8 | .env not in git | M | `git ls-files \| grep -E '(^\|/)\.env' \| grep -vE '\.env\.(example\|sample\|template)$'` prints nothing; `gitleaks git .` over full history finds 0 leaks | | |
| 9 | No sensitive data in logs | M | `grep -rnE "(console\.\w+\|logger\.\w+\|log\.\w+)\(" $SRC \| grep -iE "password\|passwd\|token\|secret\|authorization\|cookie\|card"` prints nothing; sample of real logs searched for the same words | | |
| 10 | All SQL parameterized | H | Reviewer: no string-built SQL; every hit of `grep -rnE '(query\|execute\|queryRaw\|raw)\(' $SRC \| grep -F '${'` is reviewed and fixed | | |
| 11 | Form inputs validated server-side (schema parse in every mutation handler) | M | `grep -rlE "export (async )?function (POST\|PUT\|PATCH\|DELETE)\|['\"]use server['\"]" $SRC \| xargs -r grep -LE "\.(safeParse\|parse)\("` prints nothing | | |
| 12 | Output escaped, no raw innerHTML with user input | M | `grep -rlE "dangerouslySetInnerHTML\|\.innerHTML\s*=\|v-html\|\{@html" $SRC \| xargs -r grep -LE "DOMPurify\|sanitize"` prints nothing | | |
| 13 | File uploads validated by MIME and size | M | Upload a file one byte over the limit and a `.html` renamed to `.png`; both return 4xx and nothing is stored | | |
| 14 | Webhook signatures verified | H | Reviewer: each webhook handler verifies the signature before parsing (reference/architecture.md, webhooks); a forged request returns 4xx | | |
| 15 | Rate limits on auth, contact, mutations | M | `for i in $(seq 1 $((LIMIT+1))); do curl -s -o /dev/null -w '%{http_code}\n' -X POST $BASE/api/<route> -d '{}'; done \| grep -c 429` ≥ 1 for login, signup, reset, contact and each mutation route (`LIMIT` from the plan) | | |
| 16 | CORS narrow, no wildcard in production | M | `curl -sI -H 'Origin: https://evil.example' $BASE/api/<route> \| grep -i '^access-control-allow-origin'` prints nothing, never `*` | | |
| 17 | Production debugging off | M | `curl -s $BASE/api/does-not-exist-$RANDOM \| grep -E 'at .+:[0-9]+:[0-9]+\|Traceback\|stack'` prints nothing; `curl -s -o /dev/null -w '%{http_code}' $BASE/<any chunk>.js.map` returns 404; `NODE_ENV=production`, debug flags false | | |
| 18 | Vulnerable dependencies updated | H | `npm audit --omit=dev` (or `trivy fs .`) output attached; every high or critical has a fix or a written reason | | |
| 19 | Security scan run, results recorded | H | `semgrep --config auto` and a ZAP baseline scan against `$BASE`; reports attached with findings resolved or explained | | |
| 20 | No client-supplied value trusted for authorisation | H | Source marks it `[M]`, but no grep can follow a value from request to permission check. Reviewer traces user id, role, tenant id and price: each comes from the session or the database, never from the body, query or header | | |

## Privacy and Compliance (20)

| # | Item | Class | Check | Result | Evidence |
|---|---|---|---|---|---|
| 1 | Privacy policy present, linked from every page | H | Footer link on every route; page content matches what the app does | | |
| 2 | Terms of service present, linked | H | Footer link; content reviewed | | |
| 3 | Refund and return policy present | H | Page exists and is linked where payment happens | | |
| 4 | Cookie consent banner before cookies that are not strictly necessary | M | Playwright, fresh context: load the home page, read `context.cookies()` before any click; only cookies on the plan's strictly-necessary list exist. After "reject", the same holds on the next page | | |
| 5 | Form consent checkbox on every data-collection form | H | Reviewer lists every form; each has an unchecked consent box with a policy link | | |
| 6 | Data minimisation: only collect what is needed | H | Reviewer: each stored field has a stated use | | |
| 7 | External SDKs audited for what they collect | H | List of every third-party script and SDK with the data it sends | | |
| 8 | AI systems and vendor processors disclosed | H | Privacy policy names each processor and AI system | | |
| 9 | Dark patterns absent (forced continuity, confirmshaming, roach motel, hidden costs, pre-checked boxes) | H | Source marks it `[M]`; only pre-checked boxes are greppable (`grep -rnE 'type="checkbox"[^>]*(checked\|defaultChecked)' $SRC` reviewed). The other four need a flow review | | |
| 10 | Cancellation as easy as signup | H | Count steps for signup and cancel; cancel has no more steps | | |
| 11 | No hidden fees at any point in the flow | H | Source marks it `[M]`, but fees appear at runtime. Walk checkout: the first price shown equals the final charge | | |
| 12 | No fabricated reviews or testimonials | H | Source marks it `[M]`; no script can tell real from fake. Each review links to a source the reviewer can verify | | |
| 13 | No unproven claims | H | Source marks it `[M]`; same reason. Each claim has proof (copy checklist item 15) | | |
| 14 | Business legal details visible (name, address, registration, contact) | H | Footer or contact page shows all four | | |
| 15 | Age gate where the product is for minors, or COPPA / equivalent rules applied | H | Reviewer states the audience and the rule applied | | |
| 16 | Data deletion option in the account area | H | Manual: delete an account; rows removed or anonymised in the DB | | |
| 17 | Storage buckets locked (no public listing) | M | Supabase: `select id from storage.buckets where public` prints only the plan's public allowlist; S3: `aws s3api get-public-access-block --bucket <b>` shows all four blocks true; `curl -s https://<bucket-url>/` returns no listing | | |
| 18 | Alt text on every meaningful image | M | `seo-probe.py` (checklists/seo.md) "img without alt" has 0 hits | | |
| 19 | Contrast meets AA | M | `npx @axe-core/cli $BASE --tags wcag2aa` reports 0 `color-contrast` violations | | |
| 20 | Keyboard access for every interactive element | M | Playwright: press Tab until focus loops; the set of focused elements equals all visible `a[href], button, input, select, textarea, [tabindex]:not([tabindex="-1"])`, each with a visible focus ring | | |

## Stack (3)

| # | Item | Class | Result | Evidence |
|---|---|---|---|---|
| 1 | Stack chosen and stated, or Next.js default (App Router, TypeScript, Tailwind) | H | | |
| 2 | Every dependency: active (12 months), not deprecated, free commercial-use licence | H | | |
| 3 | No AGPL, GPL, Commons Clause, non-commercial (code dependencies linked into the product; Tier 3 tools that run unmodified as separate services are allowed, C19) | H | | |

## 8.1 SECURITYMAXXING (18)

| # | Item | Result | Evidence |
|---|---|---|---|
| 1 | Vulnerable dependencies | | |
| 2 | Malicious packages | | |
| 3 | Prompt injection | | |
| 4 | Unpermissioned AI access | | |
| 5 | Excessive DB permissions | | |
| 6 | Missing audit logs | | |
| 7 | No security monitoring | | |
| 8 | No backups/restore (test a real restore) | | |
| 9 | Exposed internal dashboards | | |
| 10 | Missing security headers | | |
| 11 | Insecure cookie settings | | |
| 12 | Unencrypted data | | |
| 13 | Poor tenant isolation | | |
| 14 | Unreviewed code | | |
| 15 | Mass assignment | | |
| 16 | Command injection | | |
| 17 | Insecure deserialisation | | |
| 18 | Misconfigured OAuth | | |

## 8.2 20 things so the app does not get hacked

| # | Item | Result | Evidence |
|---|---|---|---|
| 1 | Hide my API keys | | |
| 2 | Check my env variables | | |
| 3 | Protect my admin routes | | |
| 4 | Add proper authentication | | |
| 5 | Check user access | | |
| 6 | Sanitize my forms | | |
| 7 | Protect against XSS | | |
| 8 | Add rate limiting | | |
| 9 | Secure my API endpoints | | |
| 10 | Check my CORS settings | | |
| 11 | Add security headers | | |
| 12 | Turn off debug mode | | |
| 13 | Update my dependencies | | |
| 14 | Remove unused packages | | |
| 15 | Check for exposed files | | |
| 16 | Secure my database | | |
| 17 | Hash passwords properly | | |
| 18 | Check git for leaked secrets | | |
| 19 | Run a full security audit | | |
| 20 | Make no mistakes | | |

## 8.3 20 things before launch

| # | Item | Result | Evidence |
|---|---|---|---|
| 1 | Hide API keys | | |
| 2 | Purge Git secrets (including history) | | |
| 3 | Use public DB key on the client only, never the service/secret key | | |
| 4 | Enable RLS | | |
| 5 | Encrypt sensitive data | | |
| 6 | Enforce server-side auth | | |
| 7 | Lock record access | | |
| 8 | Block field tampering | | |
| 9 | Secure session cookies | | |
| 10 | Hash passwords | | |
| 11 | Rate limit login | | |
| 12 | Add bot protection | | |
| 13 | Parameterize queries | | |
| 14 | Validate all input | | |
| 15 | Escape user content | | |
| 16 | Restrict file uploads | | |
| 17 | Trim API responses | | |
| 18 | Add security headers | | |
| 19 | Force HTTPS | | |
| 20 | Scan dependencies | | |

## 8.4 20 ways someone hacks your app: audit and confirm each

Test each one against the running app and report PASS or FAIL with proof (request, response, screenshot).

| # | Attack | How it was tested | Result | Proof |
|---|---|---|---|---|
| 1 | Next.js header (check for exposed framework and version headers and known middleware bypass issues) | | | |
| 2 | .git folder exposed | | | |
| 3 | Supabase storage (public buckets, bad policies) | | | |
| 4 | Price from the browser (client-controlled prices; always compute server-side) | | | |
| 5 | Credential stuffing | | | |
| 6 | Open database | | | |
| 7 | Polyfill.io (compromised third-party scripts; audit every external script) | | | |
| 8 | SMS pumping | | | |
| 9 | Prompt injection | | | |
| 10 | Weak JWT secret | | | |
| 11 | Race condition (double spend, double redeem; use locks and transactions) | | | |
| 12 | Account pre-hijacking | | | |
| 13 | Subdomain takeover | | | |
| 14 | SSRF | | | |
| 15 | Path traversal | | | |
| 16 | Reset poisoning (Host header in password-reset links) | | | |
| 17 | Source maps exposed in production | | | |
| 18 | Clickjacking | | | |
| 19 | Open redirect | | | |
| 20 | User enumeration (login, signup and reset responses and timing) | | | |

## Part 9: tools (find each official GitHub repo by name; use what fits the stack)

| # | Tool | Used or skipped | Reason (one line if skipped) |
|---|---|---|---|
| 1 | gitleaks: secret scanning (run on full git history) | | |
| 2 | security-review | | |
| 3 | chrome-devtools-mcp | | |
| 4 | better-auth | | |
| 5 | tweakcn | | |
| 6 | claude-code-action | | |
| 7 | coolify | | |
| 8 | trivy: dependency, container and IaC scanning | | |
| 9 | umami: privacy-friendly analytics | | |
| 10 | ccusage | | |
| 11 | mem0 | | |
| 12 | OpenSpec | | |
| 13 | semgrep: static analysis | | |
| 14 | zaproxy: dynamic scan against the running app | | |
| 15 | drizzle-orm | | |
| 16 | react-bits | | |
| 17 | claude-squad | | |
| 18 | marketingskills | | |
| 19 | CheatSheetSeries (OWASP cheat sheets: follow them for auth, sessions, XSS, etc.) | | |
| 20 | claude-task-master | | |

Do not install tools that add no value to this project. For each tool skipped, write one line why. Check that every package is legitimate (name, publisher, downloads) before installing, so the audit tools themselves do not become a malicious package.

## Part 10: legal and compliance (20)

| # | Item | Result | Evidence |
|---|---|---|---|
| 1 | Privacy policy | | |
| 2 | Terms of service | | |
| 3 | Refund policy | | |
| 4 | Cookie policy | | |
| 5 | Cookie consent banner (no cookies that are not strictly necessary before consent) | | |
| 6 | Check form consents | | |
| 7 | Collect only needed data | | |
| 8 | Audit third-party SDKs | | |
| 9 | Remove dark patterns | | |
| 10 | No hidden fees | | |
| 11 | No fake reviews | | |
| 12 | No unsupported claims | | |
| 13 | Add alt text | | |
| 14 | Fix color contrast | | |
| 15 | Keyboard navigation | | |
| 16 | Business details (name, address, contact, registration) | | |
| 17 | Age consent for kids | | |
| 18 | Unsubscribe link in every marketing email | | |
| 19 | License stock images (keep proof) | | |
| 20 | Data deletion option (working, tested end to end) | | |

Policy pages must match what the app actually does. Mark them "DRAFT: review by a qualified lawyer before launch" in `MANUAL_TESTS.md`.

Rule source: masterCheckList.md "Security (20)", "Privacy & Compliance (20)", "Stack (3)", Part 8.1 to 8.4, Part 9, Part 10. The item text is verbatim; the only wording changes are `Keyboard navigation` to `Keyboard access` and `non-essential cookies` to `cookies that are not strictly necessary`, so the file passes the prose gate.
