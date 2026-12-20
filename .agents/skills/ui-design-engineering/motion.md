# Motion

Rules for UI transitions, animations, easing curves, durations, springs, choreography, gestures, interruptibility, performance, and reduced motion.

---

## 1. Frequency Gate (Decide First)

Before picking a curve or duration, check how often the action happens:

| Frequency | Examples | Rule |
| --- | --- | --- |
| **100+ times/day** | Keyboard shortcuts, command palette toggle, tab switching in dense work apps, table sorting | **No animation.** Keyboard-initiated actions are an automatic disqualifier. |
| **Tens of times/day** | Hover highlights, list navigation, quick filters | Near-imperceptible (`100-160ms` color/opacity only) or nothing. |
| **Occasional** | Modals, drawers, popovers, toasts, accordions, expandable rows | Standard crisp animation (`150-300ms`). |
| **Rare / meaningful** | Onboarding, empty-state reveal, destructive undo, milestone moments | Deliberate choreography allowed. |

Default to restraint on product UIs, dashboards, settings, and forms. Reserve scroll-linked choreography and loops strictly for editorial/marketing pages or product demos - and keep all content visible when JS is off.

---

## 2. Easing Curves

Define **one consistent easing token set per project** and never invent random `cubic-bezier()` values.

```css
:root {
  /* Fast start, smooth settle - entrances, exits, popovers, button states */
  --ease-out: cubic-bezier(0.23, 1, 0.32, 1);

  /* Smooth symmetric - moving or morphing between two visible positions */
  --ease-in-out: cubic-bezier(0.77, 0, 0.175, 1);

  /* Sheet & drawer glide */
  --ease-drawer: cubic-bezier(0.32, 0.72, 0, 1);
}
```

- A tighter UI-chrome alternative (`cubic-bezier(0.2, 0, 0, 1)`) is also valid when used consistently across a project.
- **Entering / exiting / responding to user input:** `ease-out`.
- **Moving between two on-screen positions:** `ease-in-out`.
- **Constant progress / hold-to-confirm / marquees / spinners:** `linear`.
- **Never use `ease-in`** for UI entrances, exits, or press feedback - slow starts feel sluggish.

---

## 3. Durations & Asymmetric Timing

Keep all routine interactive UI transitions **`<= 300ms`**. Exits are always faster and quieter than entrances (~60-80% of enter duration).

| Interaction | Enter Duration | Exit Duration |
| --- | --- | --- |
| Button press / tap feedback | `100-160ms` | Instant / `120-160ms` |
| Hover state / focus ring / color change | `120-180ms` | Same or faster |
| Tooltip / icon swap / micro-badge | `120-200ms` | `80-150ms` (warm-skip: `0ms` delay on adjacent hover after first open) |
| Dropdown / popover / menu | `150-250ms` | `100-160ms` |
| Modal / dialog / tab swap | `180-300ms` | `120-200ms` |
| Drawer / bottom sheet / full-screen view | `250-400ms` (max `500ms`) | Slightly faster |
| Passive hero / editorial / product demo | `400-800ms` | Non-blocking |

- Tooltip first-open delay: `300-500ms` so grazing does not flash noise; once one tooltip is open, adjacent tooltips open instantly (`0ms`).

---

## 4. Springs

Use springs when an element responds to a gesture with velocity handoff, can be interrupted/retargeted mid-flight, or travels variable distances.

- **Default:** critically damped, zero bounce (`bounce: 0`).
- **Subtle overshoot (`bounce: 0.1-0.25`):** reserve strictly for direct-manipulation momentum releases, gesture detents, or deliberately playful moments - never utility modals, tabs, tooltips, or dropdowns.

| Use Case | Time-Based Config | Physics-Based Starting Point |
| --- | --- | --- |
| Snappy control / tab indicator | `duration: 0.25-0.3, bounce: 0` | `stiffness: 350-500, damping: 32-40, mass: 1` |
| Sheet / drawer settle | `duration: 0.35-0.45, bounce: 0` | `stiffness: 300-380, damping: 30-36, mass: 1` |
| Drag detent / playful fling | `duration: 0.35, bounce: 0.15-0.2` | `stiffness: 300, damping: 24-28, mass: 1` |

---

## 5. Core Animation Techniques

- **CSS transitions first:** Prefer CSS transitions and `@starting-style` for state toggles, hover/press, and simple entrances/exits. Reach for a JS motion library only for shared-element layout morphs (`layout`/`layoutId`), velocity-handoff springs, complex exit choreography, or gesture-linked motion values.
- **Never animate from `scale(0)`:** Start scale entrances at **`scale(0.95)`** or **`scale(0.96)`** paired with `opacity: 0`.
- **Origin-aware scaling:** Anchor `transform-origin` to the trigger edge/point for popovers, dropdowns, tooltips, and context menus - never dead center on a corner-anchored menu.
- **Button press feedback:** Default to **`scale(0.97)`** on `:active:not(:disabled)` for web buttons (`scale(0.96)` for compact heavy cards, `scale(0.95)` on native touch buttons). Never scale down large full-width containers.
- **Crossfade & subtle blur masking:** For swapping icons or labels inside a fixed slot, combine `opacity` + small `scale(0.9-0.95)`. Use tiny `filter: blur(2px-4px)` only on small isolated elements - never on large regions.
- **`clip-path` & indicators:** Use `clip-path: inset(...)` or `transform: translateX(...) scaleX(...)` for sliding tab indicators, wipes, and hold-to-confirm progress fills.
- **Animated height / accordions:** Use CSS `grid-template-rows: 0fr -> 1fr` (inner wrapper with `overflow: hidden`) or measured/layout transitions - never jump `height: 0 -> auto`.
- **Explicit `transition-property`:** Always list exact properties (e.g., `transition: transform 160ms var(--ease-out), opacity 160ms var(--ease-out)`). **Never use `transition: all`.**

```css
/* Origin-aware popover with CSS transitions and @starting-style */
.popover {
  transform-origin: var(--transform-origin, top center);
  opacity: 1;
  transform: scale(1) translateY(0);
  transition:
    opacity 180ms var(--ease-out),
    transform 180ms var(--ease-out),
    display 180ms allow-discrete,
    overlay 180ms allow-discrete;
}

.popover[data-ending-style],
.popover:not(:popover-open) {
  opacity: 0;
  transform: scale(0.96) translateY(-4px);
}

@starting-style {
  .popover:popover-open {
    opacity: 0;
    transform: scale(0.96) translateY(-4px);
  }
}

/* Button press */
.button {
  transition: transform 160ms var(--ease-out), background-color 150ms var(--ease-out);
}
.button:active:not(:disabled) {
  transform: scale(0.97);
}
```

### Copy Button Morph & Loading Button State (Zero Size Shift)
- **Copy icon -> tick SVG morph:** Keep it quiet and lightweight. Stack both SVGs inside one **fixed-size slot** (e.g., `16px x 16px`). Crossfade with a tiny scale (`opacity: 0 -> 1`, `scale(0.85) -> scale(1)`, `150-180ms var(--ease-out)`). **No heavy motion** (no bouncing springs, no spinning/rotating flips, no blur bursts, no decorative particles).
- **Never change button size:** Keep exact button width, height, and padding fixed across idle, loading, and copied states. If label text changes (e.g., `"Copy"` -> `"Copied"` or `"Save"` -> `"Saving..."`), stack all labels in a single CSS Grid cell (`grid-area: 1 / 1`, inactive state `opacity: 0; visibility: hidden;`) so the widest state locks the button width.
- **Loading state motion:** Place the spinner in the same fixed icon slot or centered overlay while the button stays locked to its resting size. Use steady `linear` rotation (`600-800ms`) for the spinner and a `150ms var(--ease-out)` opacity transition. Delay showing the spinner `150-200ms` on fast requests so it never flashes. No pulsing, shaking, or growing buttons.
- **Reduced motion:** Keep the `150ms` opacity crossfade and drop `scale()` under `@media (prefers-reduced-motion: reduce)`.

```css
/* Fixed-size icon slot for copy -> tick morph (no layout or button shift) */
.icon-slot {
  position: relative;
  display: inline-grid;
  width: 16px;
  height: 16px;
  flex-shrink: 0;
}

.icon-slot > svg {
  grid-area: 1 / 1;
  transition: opacity 160ms var(--ease-out), transform 160ms var(--ease-out);
}

.icon-slot .icon-check {
  opacity: 0;
  transform: scale(0.85);
}

.copy-btn[data-copied="true"] .icon-copy {
  opacity: 0;
  transform: scale(0.85);
}

.copy-btn[data-copied="true"] .icon-check {
  opacity: 1;
  transform: scale(1);
}

/* Lock button width across idle / loading / copied labels */
.btn-label-stack {
  display: inline-grid;
  place-items: center;
}

.btn-label-stack > * {
  grid-area: 1 / 1;
  transition: opacity 150ms var(--ease-out);
}

.btn-label-stack > [data-hidden="true"] {
  opacity: 0;
  visibility: hidden;
  pointer-events: none;
}

@media (prefers-reduced-motion: reduce) {
  .icon-slot > svg {
    transform: none !important;
  }
}
```

---

## 6. Choreography & Stagger

- **One primary focal point per beat.** Do not animate header, sidebar, grid, and footer independently in conflicting directions.
- **Stagger step delay:**
  - Dense rows / list items: **`30-50ms`**
  - Cards / medium blocks: **`60-80ms`**
  - Rare single-shot hero/editorial entrance: **`80-150ms`** max
- **Cap total sequence spread (~`400-500ms`)** so users never wait for content; items past ~6-8 appear together.
- **Overlap beats** (~40-60% completion) rather than strictly chaining end-to-start.
- **Exits collapse together quickly** (`100-180ms`) - do not reverse-stagger item by item.
- **Direction matches causality:** Navigation slides match forward/back history; drawers exit toward the edge they entered from.

---

## 7. Interruptibility

- **Every interactive transition must be interruptible and retargetable mid-flight.** Rapid open->close->open must redirect smoothly from current position and velocity - never snap to `0` or freeze.
- **Prefer transitions and springs over `@keyframes`** for stateful UI controls (`@keyframes` snap harshly when interrupted).
- **Exiting overlays must never block clicks:** apply `pointer-events: none` immediately when closing starts.
- **Single source of truth for open/close state** - avoid dual booleans (`isOpen` + `isClosing`) that drift out of sync.
- Guard async unmount callbacks, cancel stale timers on reopen, and verify rapid clicks, mid-flight reverses, and `Escape` during enter.

---

## 8. Gestures & Direct Manipulation

1. **1:1 drag tracking:** Disable transitions on the tracked property during drag; move directly with `transform` at zero lag.
2. **Capture the pointer:** Use `setPointerCapture(pointerId)` on `pointerdown` so fast drags outside bounds never drop.
3. **Rubber-banding at limits:** Apply progressive resistance past min/max edges instead of hard stops or linear drift.
4. **Velocity handoff:** Dismiss on **exit velocity** as well as distance (a short quick flick must dismiss a drawer/toast). Feed release velocity directly into the settling spring.
5. **Linked continuous values:** Tie backdrop opacity, background card scale, corner radius, or reveal-icon scale directly to drag progress.
6. **Directional lock:** Declare `touch-action` (`pan-y` / `pan-x` / `none` on active handle) so horizontal swipes never hijack vertical scrolling.
7. **Always provide a non-gesture alternative:** Backdrop click, close button, and `Escape` key must work alongside swipe/drag.
8. **Hold-to-confirm:** Deliberate linear fill (`600-1200ms`), fast release reset (`150-200ms` ease-out), and abort on pointer cancel.

---

## 9. Performance

- Target **`16.67ms` (60fps)** and **`8.33ms` (120Hz)**.
- **Animate composite-only properties:** `transform`, `opacity`, `clip-path`.
- **Avoid animating layout/paint properties:** `width`, `height`, `top`, `left`, `right`, `bottom`, `margin`, `padding`, `border-width`, `font-size`, large `box-shadow`, and large-area `filter: blur()`.
- **Avoid ancestor CSS-var animation:** Updating `--x` on a high ancestor recalculates styles across its whole subtree every frame. Mutate `transform` directly on the target element.
- **Zero React re-renders per frame:** Never call `setState` in `onScroll`, `onDrag`, `onPointerMove`, or `requestAnimationFrame`. Use motion values or direct refs.
- **Restrain `will-change`:** Apply `will-change: transform, opacity` only to actively animating or profiled bottlenecks - never on `*` or permanently across long lists.
- Profile with **4x-6x CPU throttling** and real mid-tier mobile hardware when possible.

---

## 10. Reduced Motion & Comfort Preferences

Gate spatial motion (translate, scale, blur, slide, zoom, smooth scroll) with **opt-in `@media (prefers-reduced-motion: no-preference)`**. In JS, check `useReducedMotion()` (or global reduced-motion config). When reduced motion is requested, keep subtle **`100-200ms` opacity cross-fades** so state changes remain clear without physical movement.

```css
@media (prefers-reduced-motion: no-preference) {
  .modal-enter {
    transform: translateY(8px) scale(0.97);
    transition: transform 220ms var(--ease-out), opacity 180ms var(--ease-out);
  }
}

@media (prefers-reduced-motion: reduce) {
  .modal-enter {
    transform: none;
    transition: opacity 150ms ease-out;
  }
  html {
    scroll-behavior: auto;
  }
}
```

Also respect `prefers-reduced-transparency: reduce` (swap blurred glass for opaque surfaces).

---

## 11. Removing Sluggish Motion (Check Before Adding)

Strip gratuitous scroll-reveal fades on every section, infinite idle bounce/pulse loops, `transition: all`, and sluggish `>300ms` hovers. Before removing an exit animation, check whether anything depends on exit callbacks, focus restoration timing, ARIA cleanup, or conditional spacing, and delete orphaned keyframes/variants/imports.
