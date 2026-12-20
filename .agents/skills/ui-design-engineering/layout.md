# Layout, Grouping & Spacing

Rules for proximity, alignment, reading order, flex/grid safety, sticky headers, modals, overflow disclosure, safe areas, and logical CSS for RTL.

---

## 1. Visual Grouping & Alignment

- **Proximity over boxes:** Use tighter spacing inside related groups (label + input, title + subtitle) and generous spacing between distinct groups. Don't wrap items in extra borders when whitespace already groups them.
- **Clear hierarchy:** Establish unmistakable alignment axes and visual priority so primary actions stand apart from secondary/peer controls.
- **DOM order matches visual order:** Avoid `order` hacks or `flex-direction: row-reverse` that scramble keyboard tab sequence and screen-reader reading order.

---

## 2. Flex & Grid Blowout Prevention

Prevent long words, URLs, code, or translated strings from pushing siblings off-screen:

```css
/* Fixed icons, avatars, badges, and buttons inside flex rows */
.flex-fixed {
  flex-shrink: 0;
}

/* Wrapping or truncating text children inside flex rows */
.flex-text {
  min-width: 0;
}

/* Grid tracks holding variable text, tables, or code */
.grid-safe {
  display: grid;
  grid-template-columns: minmax(0, 1fr) minmax(0, 2fr); /* never bare 1fr */
}
```

- Pair shrinking text containers with `overflow-wrap: break-word` (for wrapping) or full truncation rules (for ellipsis).

---

## 3. Logical CSS Properties (Automatic RTL Mirroring)

Use logical properties instead of physical `left`/`right` so `dir="rtl"` mirrors cleanly with zero overrides:

| Avoid (Physical) | Use (Logical) |
| --- | --- |
| `margin-left` / `margin-right` | `margin-inline-start` / `margin-inline-end` |
| `padding-left` / `padding-right` | `padding-inline-start` / `padding-inline-end` |
| `left` / `right` | `inset-inline-start` / `inset-inline-end` |
| `border-left` / `border-right` | `border-inline-start` / `border-inline-end` |
| `text-align: left` | `text-align: start` |

Reserve physical values only for intentionally unmirrored details (e.g., play-triangle optical nudge).

---

## 4. Safe Areas, Clearance & Full-Bleed Layouts

- Set `viewport-fit=cover` in the viewport meta tag when rendering edge-to-edge on mobile.
- Pad edge buttons and bottom bars away from notches/home indicators:
  ```css
  padding-inline: max(16px, env(safe-area-inset-left)) max(16px, env(safe-area-inset-right));
  padding-bottom: env(safe-area-inset-bottom);
  ```
- Maintain **`16px` inline edge clearance** for buttons and controls on mobile.
- Keep **critical actions in normal flow or stable chrome** - never floating over text or clipped by narrow/short viewports.

---

## 5. Modals, Sticky Headers & Scroll Disclosure

- **Tall modals:** Never cut off submit/close buttons on short screens or at 200% zoom:
  ```css
  .modal {
    display: flex;
    flex-direction: column;
    max-height: 100dvh;
  }
  .modal-body {
    overflow-y: auto;
    overscroll-behavior: contain;
  }
  /* Header and action footer sit OUTSIDE .modal-body */
  ```
- **Sticky header offset:** Set `scroll-margin-top` (equal to sticky header height + breathing room) on anchor targets and focused inputs so sticky bars never cover them during anchor jumps or keyboard focus.
- **Scroll containment:** Set `overscroll-behavior: contain` on every scrollable dialog, drawer, menu, popover, and side panel so scrolling past the end never scrolls the page behind.
- **Horizontal scroll disclosure:** Let the next card/tab visibly peek past the right edge (and/or subtle edge fade) so users can see the row scrolls horizontally.
- **Truncation access:** Every truncated label or cell needs a way to read the full value (expand, accessible tooltip on focus/touch, or wrapping). Truncating critical info with no path to the full text is a severe defect.

---

## 6. Stacking Layers (`z-index`)

Use a small named scale instead of arbitrary `z-[9999]` values, and contain local layers with `isolation: isolate`:

```css
:root {
  --z-base: 0;
  --z-sticky: 20;
  --z-dropdown: 40;
  --z-overlay: 60;
  --z-modal: 80;
  --z-toast: 100;
  --z-tooltip: 120;
}

.component-root {
  isolation: isolate; /* keeps internal z-index values from leaking out */
}
```
