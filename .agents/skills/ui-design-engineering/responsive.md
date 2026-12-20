# Responsive & Mobile

Rules for viewport coverage, container queries, touch targets, hover gating, tap highlights, dynamic viewport units, mobile keyboards, and scroll behavior.

---

## 1. Breakpoints & Viewport Coverage

- **Always test at `320px`** - required for clean reflow at 400% zoom with zero horizontal page scrolling.
- Standard viewport sweep widths:
  - **`320px`** (minimum reflow width)
  - **`375px` / `390px`** (mobile portrait)
  - **`768px`** (tablet portrait)
  - **`844 x 390`** (landscape phone)
  - **`1024px`** (tablet landscape / small laptop)
  - **`1280px`** & **`1440px`** (standard desktop)
  - **`1920 x 1080`** (wide desktop)
- **Container queries first for reusable components:** Use `container-type: inline-size` for widgets that appear in sidebars, drawers, cards, or split panes - don't rely solely on global viewport breakpoints.

---

## 2. Touch Targets & Hit Areas

| Target | Minimum / Guideline |
| --- | --- |
| Hard failure floor (all web interactive controls) | **`24 x 24px`** |
| Touch / mobile recommended target | **`44 x 44px`** (`44 x 44pt` on iOS, **`48 x 48dp`** on Android) |
| Primary desktop control target | **`40 x 40px`** |

- When a visual icon is small (`16-20px`), expand the interactive hit area using invisible padding or a `::after` pseudo-element without overlapping neighboring controls.

---

## 3. Pointer-Gated Hover & Tap Highlights

```css
/* Remove duplicate default gray tap flash where custom active states exist */
html {
  -webkit-tap-highlight-color: transparent;
}

/* Gate ALL hover styles so touch devices don't get stuck :hover states after tapping */
@media (hover: hover) and (pointer: fine) {
  .control:hover {
    background-color: var(--color-bg-hover);
  }
}
```

- **Tailwind CSS note:** Tailwind v4 compiles `hover:` inside `@media (hover: hover)` by default. Tailwind v3 does **not** - wrap hover utilities explicitly when targeting touch devices.
- Keep custom press feedback (`scale(0.97)` web, `scale(0.95)` native touch) fast and crisp so taps feel responsive immediately.

---

## 4. Dynamic Viewport Units & Mobile Chrome

- Use **`100dvh`** for fixed app shells, drawers, and full-height modals that must track visible space as browser toolbars expand/collapse.
- **Do not use `100dvh` on scrolling marketing/editorial hero sections** (causes mid-scroll layout jumps on mobile); use `100svh` or intrinsic padding instead.
- Set `viewport-fit=cover` and respect hardware notches and home indicators via `env(safe-area-inset-top | right | bottom | left)`.
- Provide light and dark `<meta name="theme-color">` tags so mobile browser chrome matches the active appearance.

---

## 5. Mobile Inputs, Keyboards & Scroll Behavior

- **Minimum `16px` font size** on `input`, `textarea`, and `select` on mobile to prevent iOS Safari from auto-zooming on focus.
- Set appropriate **`inputmode`** and **`enterkeyhint`** attributes (`numeric`, `decimal`, `email`, `tel`, `search`, `url`).
- Prevent unwanted scroll chaining / pull-to-refresh inside sheets, drawers, and carousels with `overscroll-behavior: contain` (or `none` on dedicated scroll roots).
- Declare explicit **`touch-action`** (`pan-y`, `pan-x`, or `none` strictly on active drag handles) so gestures never block normal vertical scrolling.
- Use `scroll-snap-type` for horizontal mobile carousels and keep the next item peeking into view as a scroll cue.
- **Real hardware note:** Desktop browser emulation cannot catch true touch latency, iOS Safari `dvh`/zoom quirks, safe-area cutouts, rubber-banding, or 120Hz frame drops - note when real-device verification is still required.
