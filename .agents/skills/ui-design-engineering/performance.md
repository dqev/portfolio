# Performance & Layout Shift (CLS)

Rules for preventing Cumulative Layout Shift (CLS), stabilizing fonts and media, avoiding scroll jumps, and profiling real rendering performance. For the step-by-step workflow to hit Lighthouse Performance `100` with a screenshot design lock, see [lighthouse-performance.md](./lighthouse-performance.md).

---

## 1. CLS Thresholds

| Rating | CLS Score |
| --- | --- |
| **Good** | **`< 0.1`** |
| **Needs Improvement** | `0.1 - 0.25` |
| **Poor** | **`> 0.25`** |

---

## 2. Reserve Space Before Data Arrives

- **Images, videos, embeds, inline SVGs:** Always declare explicit `width`/`height` attributes or CSS **`aspect-ratio`**.
- **Async data & Suspense:** Match skeleton placeholder height and line count to the real loaded content.
- **Dynamic numbers:** Apply `font-variant-numeric: tabular-nums` so ticking timers, prices, and counters never resize surrounding layouts.
- **Loading buttons:** Reserve the button's resting width (or overlay the spinner with absolute positioning while keeping the label `visibility: hidden`) so buttons don't snap wider/narrower during submit.
- **Banners & late inserts:** Reserve height for top announcements or insert new items below the viewport so content under the user's cursor never jumps downward.

---

## 3. Scrollbars, Anchoring & Fonts

- **Scrollbar width jump (~15px shift):** Add **`scrollbar-gutter: stable;`** on `html` when navigation switches between short (non-scrolling) and tall (scrolling) pages.
- **Font swap reflow:** Serve **`woff2`**, use `font-display: swap` (or `optional` for strict zero-shift body text), and add metric-matched fallback `@font-face` descriptors (`size-adjust`, `ascent-override`, `descent-override`, `line-gap-override`) generated from real font metrics - never guessed.
- **Scroll anchoring:** Use `overflow-anchor: none` selectively only where prepended feeds or dynamic headers trigger unwanted scroll jumps.
- **Viewport height jumps:** Use `100svh` or intrinsic padding on scrolling sections; reserve `100dvh` for fixed app shells and drawers.

---

## 4. Runtime & Animation Performance

- Frame budgets: **`16.67ms` (60fps)** / **`8.33ms` (120Hz)**.
- Animate compositor-only properties: **`transform`**, **`opacity`**, **`clip-path`**.
- Avoid animating layout properties (`width`, `height`, `top`, `left`, `margin`, `padding`), large `filter: blur()`, or CSS variables on high ancestors.
- Avoid `setState` per frame inside `scroll`, `pointermove`, `drag`, or `requestAnimationFrame` handlers - mutate refs or motion values directly.
- Apply `will-change` sparingly only while animating or on profiled bottlenecks.
- Virtualize or paginate long lists (`1,000+` rows) instead of mounting thousands of DOM nodes.
- **Measure empirically:** Record under **4x-6x CPU throttling** and throttled network using `layout-shift` PerformanceObserver entries (and real mid-tier phones) rather than guessing from a fast desktop.
