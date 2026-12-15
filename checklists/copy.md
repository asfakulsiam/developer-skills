# Copy checklist (20)

Use on every page of site copy before it ships. Fill in Result as PASS, FAIL or N/A. PASS needs evidence: a command output, a file path or a reviewer note. N/A needs a reason. A FAIL blocks the deliverable until fixed and re-checked.

`COPY` below means the files that hold page copy: `content/`, `*.mdx`, i18n JSON, CMS export. Set it once:

```bash
COPY=$(git ls-files 'content/**' '*.mdx' 'locales/**' 'messages/**' 2>/dev/null)
```

| # | Item | Class | Check | Result | Evidence |
|---|---|---|---|---|---|
| 1 | No em dashes in body text | M | `python3 slop-check/check-prose.py --copy $COPY` (0 em dashes allowed) and `grep -rl '—' out/ .next/server/app/ --include='*.html'` returns nothing | | |
| 2 | No two-beat antithesis (`not just X, but Y`) | M | `check-prose.py --copy $COPY` pattern "Two-beat antithesis" has 0 hits | | |
| 3 | No aphorism formulas (`It's not X, it's Y`) | M | `check-prose.py --copy $COPY` pattern "Aphorism formula" has 0 hits | | |
| 4 | Specific headlines, not generic | H | Reviewer: each h1/h2 names the product, buyer or result; a headline that fits any competitor fails | | |
| 5 | Benefit before feature | H | Reviewer: in each section the first sentence states what the buyer gets | | |
| 6 | Sell above the fold | H | Screenshot at desktop width and 375w: value statement plus primary CTA visible without scrolling | | |
| 7 | Break up blocks of text | H | Reviewer at 375w: long blocks split into short paragraphs, lists or subheads | | |
| 8 | Punchy, not padded | H | Reviewer: delete each sentence in turn; if meaning survives, the sentence goes | | |
| 9 | Keep copy scannable | H | Reviewer: headings and first words carry the page when read alone | | |
| 10 | Body supports the headline | H | Reviewer: every section body proves its own heading | | |
| 11 | Cut generic openers (`In today's world...`) | H | `check-prose.py` opener patterns give 0 hits; reviewer checks openers the regex misses | | |
| 12 | Remove unnecessary info | H | Reviewer: each item answers a buyer question or is cut | | |
| 13 | Objections before the CTA | H | Reviewer: price, risk, effort and trust objections answered above each primary CTA | | |
| 14 | 1 to 3 key points per section | H | Reviewer: count points per section | | |
| 15 | Cut fabricated claims | H | Reviewer: every number, award, client and quote links to proof the reviewer can open; no proof, cut it | | |
| 16 | CTAs: clear verb plus outcome | H | List every button and link label; each is verb plus outcome ("Book a call", not "Submit") | | |
| 17 | Talk to one buyer | H | Reviewer: one named persona; "you" means that person throughout | | |
| 18 | One idea per section | H | Reviewer: a one-line summary per section has no "and" joining two ideas | | |
| 19 | Proof next to the claim | H | Reviewer: each claim has its proof (number, logo, quote, link) in the same section | | |
| 20 | Write for lazy people (skim-level readability) | H | Reviewer: a five-second skim gives what, for whom and next step | | |

Rule source: masterCheckList.md "Copy (20)". Items 1 to 3 run in the `--copy` prose gate, so they also block CI.
