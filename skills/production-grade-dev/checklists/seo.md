# SEO checklist (20)

Run on every public route before launch and after every deploy (C16). Fill in Result as PASS, FAIL or N/A. PASS needs evidence (command output, report path, screenshot). N/A needs a reason.

Set once:

```bash
BASE=https://example.com          # deployed or preview URL
OUT=out                           # built static HTML (Next.js export: out/, Astro: dist/)
ROUTES=$(curl -s $BASE/sitemap.xml | grep -oE '<loc>[^<]+' | sed 's/<loc>//')
```

The HTML probe used by items 4 to 11. Save it as `seo-probe.py` in the project (stdlib only):

```python
import sys, re, html.parser, pathlib, collections
class P(html.parser.HTMLParser):
    def __init__(s): super().__init__(); s.t=None; s.intitle=False; s.title=""; s.h=[]; s.imgs=[]; s.links=0; s.meta={}; s.ld=0; s.canon=False
    def handle_starttag(s, tag, a):
        a=dict(a)
        if tag=="title": s.intitle=True
        if re.fullmatch(r"h[1-6]", tag): s.h.append(int(tag[1]))
        if tag=="img": s.imgs.append(a)
        if tag=="a" and (a.get("href") or "").startswith("/"): s.links+=1
        if tag=="meta" and a.get("name"): s.meta[a["name"]]=a.get("content") or ""
        if tag=="meta" and a.get("property"): s.meta[a["property"]]=a.get("content") or ""
        if tag=="link" and a.get("rel")=="canonical": s.canon=True
        if tag=="script" and a.get("type")=="application/ld+json": s.ld+=1
    def handle_endtag(s, tag):
        if tag=="title": s.intitle=False
    def handle_data(s, d):
        if s.intitle: s.title+=d
bad=0; titles=collections.Counter(); descs=collections.Counter()
for f in pathlib.Path(sys.argv[1]).rglob("*.html"):
    p=P(); p.feed(f.read_text(errors="ignore")); err=[]
    is_err=re.search(r"(404|500|_error|not-found)", str(f))
    t=p.title.strip(); d=p.meta.get("description",""); titles[t]+=1; descs[d]+=1
    if not t or len(t)>60: err.append(f"title {len(t)} chars")
    if not d or len(d)>160: err.append(f"description {len(d)} chars")
    if p.h.count(1)!=1: err.append(f"{p.h.count(1)} h1")
    if any(b-a>1 for a,b in zip(p.h,p.h[1:])): err.append(f"heading skip {p.h}")
    if any("alt" not in i for i in p.imgs): err.append("img without alt")
    if not p.canon and not is_err: err.append("no canonical")
    if "noindex" in p.meta.get("robots","") and not is_err: err.append("noindex")
    if p.links<3 and not is_err: err.append(f"{p.links} internal links")
    if "og:image" not in p.meta: err.append("no og:image")
    if err: bad+=1; print(f"✗ {f}: {', '.join(err)}")
for k,c in list(titles.items())+list(descs.items()):
    if c>1 and k: bad+=1; print(f"✗ duplicate ({c}x): {k[:60]}")
print("PASS" if bad==0 else f"FAIL: {bad}"); sys.exit(1 if bad else 0)
```

Run: `python3 seo-probe.py $OUT`.

| # | Item | Class | Check | Result | Evidence |
|---|---|---|---|---|---|
| 1 | sitemap.xml exists, lists every public route | M | `curl -sf $BASE/sitemap.xml` returns 200; every route in the router config appears in `$ROUTES` (diff the two lists) | | |
| 2 | robots.txt exists, no accidental `Disallow: /` | M | `curl -sf $BASE/robots.txt` returns 200 and `grep -E '^Disallow:\s*/\s*$'` finds nothing | | |
| 3 | No noindex on public pages | M | probe "noindex" has 0 hits; also `for u in $ROUTES; do curl -sI $u \| grep -i 'x-robots-tag:.*noindex' && echo $u; done` prints nothing | | |
| 4 | Canonical on every route (404/500/error exempt) | M | probe "no canonical" has 0 hits | | |
| 5 | Meta title unique, max 60 chars | M | probe "title" and "duplicate" have 0 hits | | |
| 6 | Meta description unique, max 160 chars | M | probe "description" and "duplicate" have 0 hits | | |
| 7 | Exactly one h1 per page | M | probe "h1" has 0 hits | | |
| 8 | Heading order has no skipped levels | M | probe "heading skip" has 0 hits | | |
| 9 | Alt text on every meaningful image, `alt=""` for decorative | M | probe "img without alt" has 0 hits; reviewer confirms `alt=""` is used only on decorative images [H part] | | |
| 10 | Schema markup (JSON-LD) on every page type the plan marks eligible | M | The plan lists eligible page types (rewrite of the source "where eligible", which no script can decide). For each listed route: `curl -s $u \| grep -c 'application/ld+json'` ≥ 1, and the Rich Results Test shows no errors | | |
| 11 | At least 3 internal links per page | M | probe "internal links" has 0 hits | | |
| 12 | Zero broken links | M | `npx linkinator $BASE --recurse` reports 0 broken | | |
| 13 | Images compressed: WebP or AVIF, responsive sizes | M | `grep -rhoE '<img[^>]+src="[^"]+\.(png\|jpe?g)"' $OUT --include='*.html'` lists only fallbacks inside a `<picture>` with an AVIF or WebP `<source>`; every content `<img>` has `srcset` or sits in `<picture>` | | |
| 14 | Core Web Vitals: LCP max 2.5s, INP max 200ms, CLS max 0.1 | M | `npx lighthouse $BASE --only-categories=performance --output=json` gives LCP ≤ 2500ms, CLS ≤ 0.1; INP from PageSpeed Insights field data (lab tools do not measure INP) ≤ 200ms | | |
| 15 | Mobile layout at 375w, no overflow | M | Playwright at viewport 375×812 per route: `document.documentElement.scrollWidth <= 375` | | |
| 16 | HTTPS enforced, no mixed content | M | `curl -sI http://<host>/` returns 301/308 to `https://`; `grep -rE 'src="http://\|href="http://' $OUT --include='*.html'` finds no asset URLs | | |
| 17 | URL slugs: lowercase, hyphens, no IDs, no params | M | `echo "$ROUTES" \| sed -E 's#https?://[^/]+##' \| grep -vE '^(/[a-z0-9]+(-[a-z0-9]+)*)*/?$'` prints nothing; also no all-digit or UUID segment | | |
| 18 | og:image present, 1200×630 | M | probe "no og:image" has 0 hits; for each og:image URL `curl -s <url> -o og && python3 -c "import struct;d=open('og','rb').read(24);print(struct.unpack('>II',d[16:24]))"` (PNG) prints `(1200, 630)`, or `identify og` if ImageMagick exists | | |
| 19 | Search Console verified, sitemap submitted | H | Screenshot of Search Console property and the sitemap status "Success" | | |
| 20 | llms.txt current with version and latest report | M | `curl -sf $BASE/llms.txt` returns 200 and contains the `version` from `package.json` (`node -p "require('./package.json').version"`) | | |

Service and local pages (router §8, catalog): title pattern `<Service> in <Serving Area>`; slug `/<service>/<area>` or `/services/<service>`, one per site (C18). Check with the probe titles and item 17.

Rule source: masterCheckList.md "SEO (20)"; productionstackrouter.md §8; masterResource.md §9.
