# Borders, Non-Border Surfaces & Elevation

Exact rules for deciding between **bordered** and **borderless (non-border)** surfaces, layered shadow rings, concentric border radius, dark-mode edges, image outlines, translucency, and optical alignment.

---

## 1. Bordered vs. Borderless (Non-Border) Surfaces

Choose edges intentionally - never mix random heavy borders and shadows on the same surface.

### Keep Real Borders On (Structural / Semantic)
Use real CSS `border` where an edge conveys structure, selection, or required contrast:
- **Dividers & separators** (hairline splits between sections or list rows)
- **Table cells & grid lines**
- **Selected / active states**
- **Form inputs, selects & textareas** (boundaries need **`3:1` non-text contrast**)
- **Focus rings** (`:focus-visible`, **`>= 3:1`** contrast)
- **Flat / editorial / high-contrast styles** where the entire design intentionally uses crisp hairline borders instead of shadows

Keep **`separator`** (divides content) and **`border`** (encloses a control) as separate semantic tokens even if they share the same value today.

### Replace Depth-Only Borders With Borderless Shadow Rings
When a border exists **only** to lift a card, button, menu, or panel off the background, replace it with a **borderless layered transparent `box-shadow` ring** - plus a **`1px solid transparent` border** so the box keeps exact size parity and stays visible when Windows High Contrast / forced-colors mode strips all `box-shadow`s:

```css
/* Light mode: 3-layer ring + lift + ambient depth */
:root {
  --shadow-border:
    0px 0px 0px 1px oklch(0 0 0 / 0.06),
    0px 1px 2px -1px oklch(0 0 0 / 0.06),
    0px 2px 4px 0px oklch(0 0 0 / 0.04);
  --shadow-border-hover:
    0px 0px 0px 1px oklch(0 0 0 / 0.08),
    0px 1px 2px -1px oklch(0 0 0 / 0.08),
    0px 2px 4px 0px oklch(0 0 0 / 0.06);
}

/* Dark mode: drop depth shadows, keep a single subtle white ring */
.dark {
  --shadow-border: 0 0 0 1px oklch(1 0 0 / 0.08);
  --shadow-border-hover: 0 0 0 1px oklch(1 0 0 / 0.13);
}

.card {
  border: 1px solid transparent; /* forced-colors fallback + exact box size */
  box-shadow: var(--shadow-border);
  transition: box-shadow 150ms ease-out;
}

@media (hover: hover) and (pointer: fine) {
  .card:hover {
    box-shadow: var(--shadow-border-hover);
  }
}
```

### When to Use Neither (Pure Whitespace / Solid Surface Shift)
- Related items already grouped by tight padding vs generous outer spacing do **not** need nested boxes or card borders around them.
- Subtle background-value steps (e.g., panel on slightly tinted canvas) replace unnecessary box-in-box-in-box borders.
- **Anti-pattern:** Stacking 3+ nested bordered containers (card inside bordered section inside bordered panel). Strip inner borders first.

---

## 2. Concentric Border Radius

Whenever a rounded child sits inside a rounded parent with a **visible, even inset**, calculate the outer radius from the inner radius:

```
outerRadius = innerRadius + padding + borderWidth
```

```css
/* Correct: concentric corners */
.card {
  border-radius: 20px; /* 12 + 8 (borderless) */
  padding: 8px;
}
.card-inner {
  border-radius: 12px;
}

/* Wrong: identical radius on parent and child creates pinched corners */
.card {
  border-radius: 12px;
  padding: 8px;
}
.card-inner {
  border-radius: 12px;
}
```

- **Cutoff exception:** Past **`24px`** of padding, or when padding is deliberately asymmetric, treat parent and child as independent surfaces and use each surface's own radius token.
- Include `borderWidth` when the parent has a visible/transparent `1px` border (`12 + 8 + 1 = 21px`).

---

## 3. Image & Media Outlines

Give **content images** (photos, screenshots, avatars, previews) a **`1px` inset pure black/white outline** so light/dark edges never bleed into matching page backgrounds:

```css
:root {
  --image-outline: oklch(0 0 0 / 0.1);
}
.dark {
  --image-outline: oklch(1 0 0 / 0.1);
}

.content-image {
  outline: 1px solid var(--image-outline);
  outline-offset: -1px;
}
```

- **Exact opacity:** `0.1` - **not** `0.15`.
- **Pure black or white only:** Never use palette near-blacks (`slate`, `zinc`), hex tints, or accent colors (tints show as colored fringes).
- **Use `outline` (not `border`):** Never alters layout size and follows `border-radius` at `outline-offset: -1px`.
- **Skip** transparent artwork such as logos, icons, and cutout illustrations.
- Add a soft linear gradient scrim whenever text sits over variable photography.

---

## 4. Translucent Surfaces & Glass

- Pair `backdrop-filter: blur(...) saturate(...)` with a semi-transparent background that keeps **`>= 4.5:1`** text contrast against both the lightest and darkest content that can scroll underneath.
- Provide an opaque solid fallback under `@media (prefers-reduced-transparency: reduce)`.
- Do not overuse glass/blur on every card; reserve translucency for floating overlays, sticky chrome, or navigation bars over rich media.

---

## 5. Optical Alignment

Nudge elements slightly by eye where pure mathematical centering feels unbalanced:

- **Buttons with text + icon:** Start by giving the icon side **`2px` less padding** than the text side:
  ```css
  .button-with-trailing-icon {
    padding-inline-start: 16px;
    padding-inline-end: 14px;
  }
  ```
- **Play button triangles:** Shift toward the tip (`transform: translateX(2px)`). Keep this **physical** (do not mirror in RTL - media playback icons never flip).
- **Asymmetric icons (stars, arrows, carets):** Fix the SVG `viewBox`/path at the source. Only nudge the wrapper (`translate-x-px`) when the asset cannot be edited.

---

## 6. Quick Detection Checks

| Pattern Found | Fix |
| --- | --- |
| Padded parent + child share the same `border-radius` (padding `<= 24px`) | Add `padding + borderWidth` to outer radius |
| `box-shadow: 0 0 0 1px` ring with no `border` beside it | Add `border: 1px solid transparent` |
| Tinted/palette/hex outline on content `<img>` | Switch to `oklch(0 0 0 / 0.1)` light / `oklch(1 0 0 / 0.1)` dark |
| Logo or transparent illustration has an edge outline | Remove outline |
| Nested box-in-box-in-box depth borders | Remove inner borders; rely on spacing or subtle surface step |
| Card surface uses harsh `1px` border purely for elevation (in elevated UI style) | Replace with `--shadow-border` + transparent `1px` border |
