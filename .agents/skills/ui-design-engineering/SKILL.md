---
name: ui-design-engineering
description: Required entry point for designing, building, polishing, auditing, and reviewing web and app user interfaces, SEO, and performance. Forces reading all 16 companion files in this folder before any edit or review, covering motion, typography, borders vs. non-border surfaces, color & dark mode, layout, icons & media, responsive/mobile ergonomics, accessibility, UI states & forms, UX writing, performance/CLS, Lighthouse 100 optimization, SEO, AI writing detection, anti-slop rules, and review checklists.
---

# UI Design Engineering

Practical, exact rules for building interfaces that look intentional, feel responsive, stay accessible, and hold up under real data and devices.

---

## MANDATORY FIRST STEP: READ ALL 16 FILES BEFORE ACTING

**STOP. Do not plan, design, write code, edit files, or produce an audit after reading only `SKILL.md`.**

`SKILL.md` is only the index and quick-rule summary. The exact values, code templates, thresholds, and edge cases live inside the 16 companion files below. **Before answering or editing anything, you must read EVERY single file below in full** (no skipping, no skimming, no guessing rules from the table):

1. Open all 16 files in parallel (or in small batches if tool limits apply).
2. Read every line of each file from start to finish.
3. Do not treat any file as optional: cross-cutting rules (keyboard-only punctuation, contrast, reduced motion, borders vs. shadow rings, reflow, anti-slop, SEO, and state handling) apply across tasks.
4. Before your final response or first code edit, verify you have read all **16/16** files in this session. If any file could not be read, stop and report which file failed instead of guessing its contents.

| # | File | What It Covers |
| --- | --- | --- |
| 1 | [motion.md](./motion.md) | Frequency gate, easing curves, durations, springs, CSS transitions, stagger, interruptibility, gestures, GPU performance, reduced motion |
| 2 | [typography.md](./typography.md) | Size floors, iOS `16px` input zoom fix, type scale, unitless line-height, `em` tracking, measure (`60-75` chars), wrapping, truncation, tabular numbers, plain keyboard punctuation, fonts, bidi |
| 3 | [borders-and-surfaces.md](./borders-and-surfaces.md) | **Bordered vs. borderless (non-border)** surfaces, layered shadow rings, forced-colors fallback, concentric corner radius, image outlines, glass/blur, optical alignment |
| 4 | [color.md](./color.md) | OKLCH ramps, chroma/neutral rules, 3-tier semantic token naming, gradients, WCAG 2.2 AA + APCA contrast, dark mode, `prefers-contrast: more` |
| 5 | [layout.md](./layout.md) | Grouping & proximity, DOM/visual order, flex/grid blowout safety (`min-width: 0`, `minmax(0, 1fr)`), logical CSS for RTL, safe areas, tall modals, sticky offsets, named `z-index` scale |
| 6 | [icons-and-media.md](./icons-and-media.md) | Single icon family, rendered stroke weights (`1.5px` / `2px` / `2.5px`), native grids, `currentColor`, outline vs. fill pairs, RTL mirroring, aspect ratios, logos |
| 7 | [responsive.md](./responsive.md) | Breakpoints (`320px-1920px`), container queries, touch targets (`24`/`40`/`44`/`48`), hover gating, tap highlight, `dvh`/`svh`, mobile keyboards, scroll containment |
| 8 | [accessibility.md](./accessibility.md) | Four rules of ARIA, links vs. buttons, `:focus-visible`, focus trapping & `inert`, roving tabindex, live regions, forms, zoom/reflow, drag alternatives |
| 9 | [states-and-forms.md](./states-and-forms.md) | 5 mandatory states, undo vs. confirmation, validation timing, IME handling, `:focus-within`, clipboard feedback, adversarial edge-case matrix, throwaway harness cleanup |
| 10 | [writing.md](./writing.md) | Plain keyboard punctuation, voice & tone by stakes, verb-first labels, error copy, empty states, placeholders, flow vocabulary, i18n expansion & `Intl`/ICU formatting |
| 11 | [performance.md](./performance.md) | CLS (`< 0.1`), space reservation, `scrollbar-gutter: stable`, font metric overrides, scroll anchoring, frame budgets & CPU throttling |
| 12 | [lighthouse-performance.md](./lighthouse-performance.md) | Step-by-step Lighthouse Performance `100` loop (median of 3 runs, mobile + desktop), Playwright screenshot design lock, zero visual change |
| 13 | [seo.md](./seo.md) | Technical SEO, crawl/indexation, Core Web Vitals, title tags, E-E-A-T, rankings push, international/hreflang SEO, local SEO |
| 14 | [ai-detection.md](./ai-detection.md) | Plain keyboard punctuation (hyphen over em/en dash), overused AI verbs/adjectives/transitions, stock phrases, filler words, academic tells, natural-copy self-check |
| 15 | [anti-slop.md](./anti-slop.md) | Visual anti-slop rules (gradients, card-grid spam, eyebrows, font defaults, badges, fake dots), hero/nav restraint, and honest charts/data viz |
| 16 | [review-and-checklist.md](./review-and-checklist.md) | Build/audit workflow, anti-boilerplate defaults, severity rubric, report table format, safety hygiene, and full pre-ship checklist |

**Quick read check (do not proceed until every box is checked in your session):**
- [ ] Read `motion.md`, `typography.md`, `borders-and-surfaces.md`, `color.md`
- [ ] Read `layout.md`, `icons-and-media.md`, `responsive.md`, `accessibility.md`
- [ ] Read `states-and-forms.md`, `writing.md`, `performance.md`, `lighthouse-performance.md`
- [ ] Read `seo.md`, `ai-detection.md`, `anti-slop.md`, `review-and-checklist.md`

---

## Non-Negotiable Core Rules

1. **Match existing project conventions first.** Extend existing tokens, components, and icon family rather than creating parallel systems.
2. **Borders vs. non-borders:** Keep real borders on dividers, tables, selected states, and form inputs (`3:1` contrast). Replace depth-only borders on elevated cards with layered transparent `box-shadow` rings + `border: 1px solid transparent` (for forced-colors parity).
3. **Concentric corners:** `outerRadius = innerRadius + padding + borderWidth` when nested padded surfaces sit within `24px` inset.
4. **Zero-motion high-frequency actions:** Never animate keyboard shortcuts, command palettes, or `100+`/day toggles. Keep routine UI transitions `<= 300ms`, exits faster than entrances, and animate only `transform`, `opacity`, and `clip-path` (never `transition: all`).
5. **Reduced motion & hover gating ship with the code:** Gate spatial motion behind `@media (prefers-reduced-motion: no-preference)` (keep `100-200ms` opacity fade fallback) and hover styles behind `@media (hover: hover) and (pointer: fine)`.
6. **Readable, stable type:** Body `16px` in `rem`, mobile inputs `>= 16px`, measure `60-75` chars (`45ch-60ch`), unitless line-height, `tabular-nums` on dynamic/aligned numbers.
7. **Contrast in both themes:** Pass WCAG 2.2 AA (`4.5:1` text, `3:1` large text & UI) and check APCA (`Lc 75` body / `Lc 60` labels) separately in light and dark mode.
8. **Reflow & touch ergonomics:** Zero horizontal overflow at `320px`; `24 x 24px` hard floor (`44 x 44px`/`pt` touch, `40 x 40px` desktop); `min-width: 0` on shrinking flex children and `minmax(0, 1fr)` on grid tracks.
9. **Complete states & honest output:** Cover Default, Empty, Loading, Error, and Pending/Success. Reserve media/skeleton space (`CLS < 0.1`). State what was verified visually vs. only in code.
10. **SEO & human writing:** Keep pages crawlable, canonicalized, and fast (`LCP < 2.5s`, `INP < 200ms`, `CLS < 0.1`), verify JS-injected schema only in rendered DOM, align title/`H1`/URL/meta, and strip AI writing tells (overused verbs/adjectives, filler phrases, smart punctuation).
11. **Plain keyboard characters only (strict preference):** Never use em dashes, en dashes, curly quotes, ellipsis characters, or any non-keyboard symbols in UI copy, docs, or prose. Use a plain hyphen (`-`), straight quotes (`"` and `'`), three dots (`...`), `x`, `->`, `<=`, `>=`, `~`, and `deg`.
