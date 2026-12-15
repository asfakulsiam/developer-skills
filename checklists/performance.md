# Performance checklist (20)

Run before launch and after every deploy (C16). Fill in Result as PASS, FAIL or N/A. PASS needs evidence (command output, Lighthouse JSON path, profiler screenshot). N/A needs a reason.

Set once:

```bash
BASE=https://example.com
OUT=out                                   # built HTML
CHUNKS=.next/static/chunks                # or dist/assets
BUDGET_KB=<from the approved plan>        # the source requires a budget; the plan declares the number
npx lighthouse $BASE --output=json --output-path=lh.json --quiet
```

Motion budget (§10): 16.7ms per frame by design; hard fail at p95 frame time above 20ms desktop or 25ms mobile at 4× CPU throttle (C15).

| # | Item | Class | Check | Result | Evidence |
|---|---|---|---|---|---|
| 1 | Images compressed, AVIF/WebP with fallback | M | Lighthouse audits `uses-optimized-images` and `modern-image-formats` score 1 in `lh.json`; content images sit in `<picture>` with AVIF/WebP `<source>` and a fallback `<img>` | | |
| 2 | Below-fold images use `loading="lazy"` | M | Playwright: load each route at 375×812, collect `img` whose `getBoundingClientRect().top > innerHeight`; every one has `loading="lazy"` | | |
| 3 | LCP image is not lazy-loaded | M | Lighthouse audit `lcp-lazy-loaded` scores 1 | | |
| 4 | Code-split, no single chunk over the declared budget | M | `find $CHUNKS -name '*.js' -size +${BUDGET_KB}k` prints nothing (sizes before gzip; state which in the plan) | | |
| 5 | API responses cached (Cache-Control on cacheable GETs) | M | For each public GET endpoint in the plan: `curl -sI $BASE/api/<route> \| grep -i '^cache-control:'` shows `max-age` or `s-maxage`; private data shows `private` or `no-store` | | |
| 6 | CDN fronts static assets | H | `curl -sI $BASE/<static asset>` shows a CDN header (`cf-cache-status`, `x-vercel-cache`, `x-cache`, `age`); reviewer confirms the provider | | |
| 7 | JS and CSS minified | M | Lighthouse audits `unminified-javascript` and `unminified-css` score 1 | | |
| 8 | No extra re-renders | H | Source marks it `[M]`, but no script can decide which renders are extra. React Profiler (or framework equivalent) on the main flows; record components that render without a prop or state change | | |
| 9 | Input handlers debounced | H | Source marks it `[M]`, but a grep cannot tell a debounced handler from one that needs none. Reviewer lists every search, resize, scroll and autosave handler and names its debounce or throttle | | |
| 10 | Large lists paginated or virtualized | H | Reviewer: every list fed by an unbounded query uses cursor pagination (reference/database.md) or a virtualizer | | |
| 11 | Unused packages removed | M | `npx knip` (or `npx depcheck`) reports 0 unused dependencies | | |
| 12 | Non-critical scripts deferred | M | `grep -rhoE '<script[^>]*src=[^>]*>' $OUT --include='*.html' \| grep -vE 'defer\|async\|type="module"'` prints nothing; Lighthouse `render-blocking-resources` scores 1 | | |
| 13 | Loading skeletons for async content | M | `bash slop-check/check-ui-states.sh` passes (card and list files need `skeleton`) | | |
| 14 | Load balancer when traffic justifies | H | Reviewer: plan states expected traffic and whether a balancer is needed | | |
| 15 | API payloads trimmed to what the client uses | H | Reviewer: compare each response's fields with the fields the client reads; no unused fields, no secret or internal fields | | |
| 16 | DB connections pooled | H | Reviewer: pool or pooler (PgBouncer, Prisma Accelerate, Supabase pooler) configured; serverless functions never open a raw connection per request | | |
| 17 | Costly query results cached | H | Reviewer: queries flagged in `EXPLAIN ANALYZE` as slow have a cache with a stated TTL and invalidation (reference/database.md, caching) | | |
| 18 | N+1 queries fixed | H | Query log of each main flow: query count does not grow with row count | | |
| 19 | Server-side caching on expensive routes | H | Reviewer: each expensive route lists its cache layer and TTL | | |
| 20 | Lighthouse run recorded with real numbers | H | `lh.json` committed or attached; report lists LCP, CLS, TBT and score. No rounded or invented numbers | | |

Rule source: masterCheckList.md "Performance (20)"; productionstackrouter.md §10 (motion budget); databasoptimizations.md (pooling, caching, N+1, pagination).
