# State and transition design system

Load this file before writing any component. SKILL.md §10 holds the binding matrix; this file holds the full contract, the rubric, worked examples and the UI checklists. Sources: tireofskills.md (state-choreography proposal), productionstackrouter.md §10.2 and §10.4, masterCheckList.md (Accessibility to Design defaults, Gate axes, Part 2, Part 11).

The problem it solves: most AI-built UIs ship one state (loaded, default) and improvise the rest. Every component gets a complete state inventory, a transition contract and motion-safety rules before code.

Order in the stack: after motion design (motomation), before implementation.

## 1. The states

12 baseline states (router §10.2), plus `optimistic` where a mutation updates the UI before the server confirms (C2):

`default` · `hover` · `focus-visible` · `active` · `disabled` · `loading` · `skeleton` · `empty` · `error` · `success` · `offline` · `reduced-motion` · `optimistic`

## 2. State inventory matrix

Tick every state for the component type before writing JSX. `slop-check/check-ui-states.sh` enforces the matrix by file name.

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

Opt out of a state only with a reason the reviewer can check:

```tsx
// slop-ignore-states: loading -- static field, no async validation
```

## 3. Transition spec

Every state pair the component can move between gets one row before code:

```
from → to | trigger | duration | easing | property | fallback
```

`fallback` is what happens under `prefers-reduced-motion` (a designed still, instant change).

## 4. Motion safety contract

- Animate `transform` and `opacity` only (C13: the stricter of the two sources; clip-path is out).
- `prefers-reduced-motion` handling is mandatory. Reduced motion is a designed static layout with instant state changes (0s), not "animations off" with content missing (C14).
- No layout-thrashing properties: width, height, top, left, margin.
- 60fps budget (16.7ms per frame). Hard fail: p95 frame time above 20ms desktop or 25ms mobile at 4× CPU throttle (C15).
- `will-change` only while the animation runs, removed after.
- Animations are interruptible: a new trigger mid-transition starts from the current value.

## 5. Focus management

- Modals trap focus while open.
- Focus returns to the trigger on close.
- Visible focus ring on every focusable element. Never `outline: none` without a replacement.
- Roving tabindex in lists, menus and toolbars: one tab stop, arrow keys move inside.

## 6. Async state contract

- An ARIA live region (`aria-live="polite"`, `role="status"` or `role="alert"`) announces loading → success or error.
- Optimistic UI ships with rollback: on failure the previous value returns and an error explains why.
- The skeleton matches final layout dimensions, so loading → loaded shifts nothing (CLS). `playwright-states.spec.ts` fails at 8px or more.
- Async actions move through idle, pending, success, error.

## 7. Validation rubric (20 points)

Run on your own output before handing back. Each point is PASS or FAIL; any FAIL means fix and re-run. Each point traces to a source rule.

| # | Question | Source |
|---|---|---|
| 1 | Did you tick every state in the §2 matrix for each component type used? | tireofskills 1 |
| 2 | Did you write a transition row for every state pair? | tireofskills 2 |
| 3 | Are all 12 baseline states defined where they apply? | router §10.2; tireofskills 3 |
| 4 | Did you define an error state for every async surface? | tireofskills 7 |
| 5 | Did you define the transition out of loading (to success and to error)? | tireofskills 7 |
| 6 | Does reduced motion give a designed still with instant changes? | tireofskills 7; C14 |
| 7 | Do animations touch only transform and opacity? | tireofskills 4; C13 |
| 8 | Is every layout-thrashing property (width, height, top, left, margin) free of transitions? | tireofskills 4, 9 |
| 9 | Is `will-change` set only during the animation? | tireofskills 4 |
| 10 | Does the main animation hold p95 frame time at most 20ms desktop, 25ms mobile at 4× throttle? | masterCheckList Motion; C15 |
| 11 | Does every modal trap focus and restore it on close? | tireofskills 5 |
| 12 | Does every focusable element show a visible focus ring? | tireofskills 5; router §10.2 |
| 13 | Do lists and menus use roving tabindex? | tireofskills 5 |
| 14 | Does a live region announce loading → success or error? | tireofskills 6 |
| 15 | Does every optimistic update roll back on failure? | tireofskills 6 |
| 16 | Does the skeleton match the final layout, with no shift on load? | tireofskills 6; router §10.2 |
| 17 | Is loading shown with a skeleton or inline progress, not a lone spinner? | tireofskills 9 |
| 18 | Are errors shown in the UI, never with `alert()`? | tireofskills 9 |
| 19 | Does every hover affordance also work on touch and keyboard? | tireofskills 9 |
| 20 | Does every disabled control say why it is disabled? | tireofskills 9 |

## 8. Worked examples

Durations and easings below are example values. The project's motion budget (SKILL.md §12 design gates) sets the real numbers.

### Button

States: default, hover, focus-visible, active, disabled, loading.

| from → to | trigger | duration | easing | property | fallback |
|---|---|---|---|---|---|
| default → hover | pointer enter | 120ms | ease-out | background via opacity layer | instant |
| default → focus-visible | keyboard focus | 0ms | none | outline ring | same |
| hover → active | pointer down | 80ms | ease-out | transform: scale(0.98) | instant, no scale |
| default → loading | click | 150ms | ease-out | opacity of label → spinner | instant swap |
| loading → success / error | response | 150ms | ease-out | opacity | instant swap |
| any → disabled | prop | 0ms | none | opacity 0.5, `aria-disabled`, tooltip with reason | same |

```tsx
<button
  className="hover:bg-ink/90 focus-visible:ring-2 active:scale-[0.98] disabled:opacity-50
             motion-reduce:transition-none motion-reduce:active:scale-100"
  data-state={state}           // default | loading | success | error
  aria-busy={state === "loading"}
  disabled={disabled}
  title={disabled ? disabledReason : undefined}
>
  {state === "loading" ? <Spinner aria-hidden /> : label}
</button>
```

### Form field

States: default, hover, focus-visible, error, disabled, loading (async validation).

| from → to | trigger | duration | easing | property | fallback |
|---|---|---|---|---|---|
| default → focus-visible | focus | 0ms | none | ring | same |
| focus → error | blur with invalid value, or server error | 150ms | ease-out | opacity of message, ring colour | instant |
| error → default | valid input | 150ms | ease-out | opacity of message | instant |
| default → loading | async check starts | 0ms | none | inline indicator, `aria-busy` | same |

Rules: the message is linked with `aria-describedby`; `aria-invalid="true"` while in error; the message area reserves its height so the layout does not shift.

### List

States: default (filled), hover, loading, skeleton, empty, error.

| from → to | trigger | duration | easing | property | fallback |
|---|---|---|---|---|---|
| skeleton → filled | data arrives | 200ms | ease-out | opacity | instant |
| skeleton → empty | zero rows | 200ms | ease-out | opacity | instant |
| skeleton → error | request fails | 200ms | ease-out | opacity | instant |
| row default → hover | pointer enter | 120ms | ease-out | background via opacity layer | instant |

Rules: skeleton rows have the same height as real rows; empty view names the next action; error view offers retry; roving tabindex across rows; the live region says "12 results" or "Could not load results".

### Modal

States: open, closed, focus-trap, focus-restore, close-on-esc.

| from → to | trigger | duration | easing | property | fallback |
|---|---|---|---|---|---|
| closed → open | trigger click | 200ms | ease-out | opacity, transform: translateY(8px → 0) | instant, no translate |
| open → closed | Esc, close button, backdrop | 150ms | ease-in | opacity | instant |

Rules: focus moves into the modal on open and is trapped; Esc closes; focus returns to the trigger on close; background is `inert`; the title is the accessible name (`aria-labelledby`).

## 9. Anti-patterns

- Spinner-only loading (use a skeleton that matches the layout).
- Error as `alert()`.
- Hover-only affordances (nothing for touch or keyboard).
- Disabled without a reason.
- Transition on height or width.
- `outline: none` with no replacement ring.
- Optimistic update with no rollback.
- Reduced motion that hides content.

## 10. UI gates (router §10.2 and §10.4)

UI gates:

- [ ] All 12 states defined: default, hover, focus-visible, active, disabled, loading, skeleton, empty, error, success, offline, reduced-motion
- [ ] `prefers-reduced-motion` handled
- [ ] Focus visible on every interactive element
- [ ] No layout shift on loading → loaded
- [ ] No purple gradient unless brand says so
- [ ] No emoji as UI labels
- [ ] No stock "AI look" (glows, sparkles, glassmorphism default)

Design gates:

- [ ] One aesthetic direction declared (not three)
- [ ] Palette chosen, not defaulted
- [ ] Type scale defined, not defaulted
- [ ] Motion budget declared (durations, easing)
- [ ] Contrast passes WCAG AA

## 11. UI checklists (masterCheckList.md)

Mark each PASS, FAIL or N/A with evidence. `M` items name their check. Where the source said `[M]` and no script can decide the item, it is `H` here and the reason is given.

### Accessibility (12)

| # | Item | Class | Check |
|---|---|---|---|
| 1 | Contrast: 4.5:1 body text, 3:1 large text and UI components | M | `npx @axe-core/cli <url> --tags wcag2aa`, 0 `color-contrast` violations |
| 2 | "Body text" = 16px or more with reading content (4.5:1). Below 16px = secondary label (3:1 minimum) | M | same axe run; axe applies the size thresholds |
| 3 | Focus-visible ring on every focusable element | M | Playwright: Tab through the page, each focused element has a non-`none` outline or box-shadow |
| 4 | Target size: 24px or more, 44px or more on touch | M | Playwright at 375w: every `a, button, input, [role=button]` box is at least 44×44; desktop at least 24×24 |
| 5 | 200% zoom: no content loss, no unreachable controls | M | Playwright at 1280w with zoom 2 (or a 640w viewport): `scrollWidth <= innerWidth`, every control still in the Tab order |
| 6 | 320px reflow: no horizontal scroll | M | Playwright at 320w: `document.documentElement.scrollWidth <= 320` |
| 7 | forced-colors mode: text remains legible | H | Source `[M]`; legibility needs eyes. Screenshot with `page.emulateMedia({ forcedColors: "active" })` reviewed |
| 8 | Keyboard trap: focus can leave every region | M | Playwright: Tab from each region reaches the next; Tab order loops back to the start |
| 9 | Semantic HTML, one h1, proper heading order | M | `seo-probe.py` (checklists/seo.md) h1 and heading-skip checks pass |
| 10 | Every interactive element has an accessible name | M | axe rules `button-name`, `link-name`, `label`: 0 violations |
| 11 | Reduced motion: complete static version, no content hidden | M | Playwright with `reducedMotion: "reduce"`: the same text content is visible as without it |
| 12 | ARIA only where semantic HTML is insufficient | H | Reviewer |

### Motion and restraint (10)

| # | Item | Class | Check |
|---|---|---|---|
| 1 | Restraint Gate Q1: does this serve hierarchy, feedback, or storytelling? | H | Reviewer |
| 2 | Restraint Gate Q2: does the brief need this to feel like itself? | H | Reviewer |
| 3 | Element cut only if both Q1 and Q2 fail | H | Reviewer |
| 4 | Only transform and opacity (clip-path removed, C13) | M | `grep -rnE 'transition(-property)?:[^;]*(width\|height\|top\|left\|margin\|padding)\|transition-all' src app` prints nothing |
| 5 | Motion tier chosen is the lowest that delivers the concept | H | Source `[M]`; "lowest that delivers" is a judgement. Reviewer records the tier and why |
| 6 | Every animation has a stated reason | H | Transition spec rows |
| 7 | Reduced motion: designed still, not "animations off" | M | `playwright-states.spec.ts` reduced-motion test, plus rubric 6 |
| 8 | Smoothness: p95 at most 20ms desktop, 25ms mobile at 4× CPU throttle | M | Chrome DevTools performance trace (or `chrome-devtools-mcp`) with 4× throttle; p95 frame time recorded |
| 9 | Reduced-motion distinctness: structurally different layout where pins exist | H | Source `[M]`; "structurally different" needs eyes. Screenshots with and without reduced motion compared |
| 10 | Progression: pinned zones must visibly change between consecutive scroll samples | M | Playwright: screenshot pinned zone at consecutive scroll offsets; image diff is non-zero |

### Typography (6)

| # | Item | Class | Check |
|---|---|---|---|
| 1 | Distinctive, high-quality typeface. Not Inter, Roboto, or system-ui unless justified. | H | Reviewer |
| 2 | Fluid scaling with `clamp()` | M | `grep -rn 'clamp(' src app styles` finds the type scale |
| 3 | Readable line lengths | H | Source `[M]`; source gives no number. Reviewer |
| 4 | Tabular figures for prices, counters, SKUs | M | `grep -rnE 'tabular-nums\|font-variant-numeric' src app styles` covers each price and counter component |
| 5 | Font loading minimizes layout shift | M | `font-display: swap` or `optional` in every `@font-face` (or `next/font`); Lighthouse CLS at most 0.1 |
| 6 | Mode declared: HOUSE (typography-led) or SERVICE (information-led) | H | Plan states the mode |

### Completeness (7)

| # | Item | Class | Check |
|---|---|---|---|
| 1 | Every route in the derived scope is built | M | Each route in the plan returns 200 (`curl -s -o /dev/null -w '%{http_code}'`) |
| 2 | Every page defines loading, empty, error, success | M | `check-ui-states.sh` passes; Next.js: `loading.tsx` and `error.tsx` exist per route segment |
| 3 | Every required legal page exists for the region | M | Each legal route in the plan returns 200 |
| 4 | Every edge case has a defined behaviour | H | Source `[M]`; edge cases come from the plan, not a script. Reviewer |
| 5 | Admin surface exists if the site type requires one | M | Admin route returns 401/302 unauthenticated (security checklist item 1) |
| 6 | Every async surface has a skeleton | M | `check-ui-states.sh` (cards and lists need `skeleton`) |
| 7 | More than the home page and one detail page | M | Same as item 1 |

### User flow (6)

| # | Item | Class | Check |
|---|---|---|---|
| 1 | Multi-route: every route reachable from home in 3 clicks or fewer | M | Breadth-first walk of internal links from `/` (Playwright or linkinator output); every route at depth 3 or less |
| 2 | Mobile interactions respond at 375px (tap, swipe, long-press) | M | Playwright at 375w with `hasTouch`: tap, swipe and long-press handlers fire |
| 3 | Form states: default, validation error, submit loading, success, server error | M | `playwright-states.spec.ts` form test, plus a mocked 500 response |
| 4 | Loading states on every async surface | M | `check-ui-states.sh` |
| 5 | 404 / error view exists | M | `curl -s -o /dev/null -w '%{http_code}' <url>/does-not-exist` returns 404 with the custom view |
| 6 | Session survives reload, back, forward, two tabs | M | Playwright: log in, reload, go back and forward, open a second page in the same context; still logged in |

### Micro-states (5)

| # | Item | Class | Check |
|---|---|---|---|
| 1 | Buttons: default, hover, focus, active, disabled, loading | M | `check-ui-states.sh` |
| 2 | Forms: default, validation error, submit loading, success, server error | M | `check-ui-states.sh` and `playwright-states.spec.ts` |
| 3 | Lists: empty, loading, error, filled | M | `check-ui-states.sh` |
| 4 | Images: loading, loaded, error | M | `check-ui-states.sh` |
| 5 | Async actions: idle, pending, success, error | M | `check-ui-states.sh` (form and button tokens) |

### Media (7)

| # | Item | Class | Check |
|---|---|---|---|
| 1 | Free-license sources only (Unsplash, Pexels, Pixabay, Coverr, Mixkit, unDraw, Lucide, Heroicons) | M | Every remote media host in the code is on that list: `grep -rhoE 'https?://[^/"]+' src app \| sort -u` reviewed against it |
| 2 | Direct URLs, no API key | M | `grep -rnE '(unsplash\|pexels\|pixabay)[^"]*(client_id\|key=)' src app` prints nothing |
| 3 | Every asset marked as placeholder | M | Each media entry in `MEDIA.md` has `placeholder` |
| 4 | Every placeholder documented in MEDIA.md | M | Every media URL from item 1 appears in `MEDIA.md` |
| 5 | No Google Images, Pinterest, or social media pulls | M | `grep -rnE 'googleusercontent\|gstatic\|pinimg\|fbcdn\|cdninstagram\|twimg' src app` prints nothing |
| 6 | No photos of real public figures | H | Source `[M]`; needs eyes. Reviewer |
| 7 | README states that placeholders must be replaced | H | Reviewer |

### Design defaults (17)

| # | Item | Class | Check |
|---|---|---|---|
| 1 | No purple gradients as the default | H | Reviewer |
| 2 | No emoji used as icons | H | Reviewer |
| 3 | Spacing and margins are consistent, not random | H | Reviewer |
| 4 | Clear visual hierarchy per page | H | Reviewer |
| 5 | Readable type sizes, not micro-text | H | Reviewer |
| 6 | Clutter removed | H | Reviewer |
| 7 | Layouts have room to breathe | H | Reviewer |
| 8 | Above the fold is polished | H | Reviewer |
| 9 | Buttons look clickable | H | Reviewer |
| 10 | No clashing colours | H | Reviewer |
| 11 | Buttons consistent across the site | H | Reviewer |
| 12 | Few scroll effects, not many | H | Reviewer |
| 13 | No custom cursor unless the concept needs it | H | Reviewer |
| 14 | Hover states on every interactive element | M | `check-ui-states.sh` |
| 15 | Loading states on every async action | M | `check-ui-states.sh` |
| 16 | Form success and error states | M | `check-ui-states.sh` and `playwright-states.spec.ts` |
| 17 | Components are references, not a menu. Compose, extend, or invent. | H | Reviewer |

The source total across its sections is 133 rules; every one is in this skill (here, in `checklists/` or in SKILL.md §11).

## 12. Gate axes

| Axis | Name | What it checks |
|---|---|---|
| c | Contrast | Per viewport 375/390/768/1440, against pixels behind text |
| o | Overflow | Per viewport |
| w | Word breaking | Display words at 375 |
| rm | Reduced motion | No content hidden only under RM |
| a | Accessible names | Every interactive element |
| n | Numbers | Values at scroll 0, scroll end, reduced motion |
| q | Motion quality | Progression, smoothness, RM distinctness |
| k | Accessibility | Focus, targets, zoom, reflow, forced colours, keyboard trap |
| C | Copy | Em dashes, antithesis, aphorisms |
| S | SEO | h1, headings, meta, canonical, og, links |
| P | Performance | JS budget, lazy-load, inline scripts |
| K | Security | Secrets in HTML, CSP, nosniff, Referrer-Policy |
| X | Completeness | Routes, states, legal, edge cases, admin |
| J | User flow | Nav, forms, 404, mobile, session |
| micro | Micro-states | Warning only |

## 13. 20 UI tips (apply where they fit; justify any skipped)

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

## 14. Design vocabulary: apply and use correctly

Kerning, optical centre, tabular numbers, layout shift, tracking, optimistic update, x-height, touch target, leading, origin-aware animation, OKLCH, widow, safe area, stagger, line length, affordance, combobox, interruptible animation, progressive disclosure, shared element transition.

## 15. Phase skills (masterCheckList.md Part 2)

Before each phase, load and follow the matching skill. Do not work from memory when a skill exists. If the skill is not installed, the matching section of this skill is the fallback (SKILL.md §15).

| # | Skill | Use it when | Fallback in this skill |
|---|---|---|---|
| 1 | discovery-and-architecture | Planning: sitemap, data model, routes, stack, handover doc | reference/architecture.md |
| 2 | ui-ux-design-system | Tokens, layouts, all states, dark/light, mobile-first | this file |
| 3 | anti-slop | Every design and copy decision | SKILL.md §12, §17 |
| 4 | frontend-engineering | Components, forms, typing, error boundaries | this file; `eslint-slop.config.mjs` |
| 5 | backend-and-api-design | Routes, services, validation, rate limits, OpenAPI | reference/architecture.md §17 |
| 6 | database-design | Schema, indexes, migrations, N+1, transactions | reference/database.md |
| 7 | auth-and-security | Sessions, RBAC, CSRF/XSS, headers, secrets, endpoint review | checklists/security.md |
| 8 | performance-and-seo | Core Web Vitals, images, caching, metadata, sitemap | checklists/performance.md, checklists/seo.md |
| 9 | accessibility-and-responsive | WCAG 2.2 AA, keyboard, 320/768/1024/1440px | §11 Accessibility above |
| 10 | testing-qa-and-release | Audits, tests, CI, production checklist | SKILL.md §13, §14 |

Anti-slop (skill 3) applies to every phase:

- No generic gradients, stock hero layouts, lorem ipsum, emoji bullets, `seamless` or `revolutionize` copy, or identical card grids.
- Use a distinctive type pair, an intentional palette, purposeful motion and real content.
- Self-check each screen: "Would a human designer ship this?"
