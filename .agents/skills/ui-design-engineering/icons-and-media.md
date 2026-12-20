# Icons, Logos & Media

Rules for icon families, stroke weight, native pixel grids, `currentColor`, outline vs. filled states, RTL mirroring, logos, and media aspect ratios.

---

## 1. Icon Library & Stroke Weight

- **Use one icon library per surface/project.** Match the repository's existing icon set first. Never mix libraries randomly on the same screen.
- **Match rendered stroke width to adjacent text weight:**

| Adjacent Text Weight | Rendered Stroke Width |
| --- | --- |
| Regular (`400`), `14-16px` | **`1.5px`** |
| Medium or Semibold (`500-600`) | **`2px`** |
| Bold (`700`) or emphasized standalone icon | **`2.5px`** |

- Stroke widths are **rendered pixels**, not raw SVG attribute values. A `24px`-grid icon rendered at `16px` scales `stroke-width="2"` down to `1.33px`. Use the library's absolute-stroke prop (e.g., `absoluteStrokeWidth`) or `vector-effect: non-scaling-stroke`.
- If an icon set has fixed strokes, keep its native weight and convey emphasis with size or color.
- Size inline icons at **`1em-1.25em`** of adjacent text so icon and label scale together.

---

## 2. Native Pixel Grid & Render-Size Quality

- **Always use SVG**, never raster icons.
- Where an icon set offers per-size grids (`16`, `20`, `24`), use the grid that matches the rendered size. Scaling a `24px` drawing down to `16px` lands off-grid and looks soft.
- Test every icon at its smallest rendered size (often `16px`); use a simplified glyph when detail turns muddy.

---

## 3. Recoloring & State Variants

- **Strip hardcoded hex fills/strokes** (`fill="#666"`, `stroke="#000"`) when importing icons - draw with **`currentColor`** and drive hover, active, selected, and disabled (`opacity: 0.4`) states via CSS.

```html
<svg fill="none" stroke="currentColor" stroke-width="2">...</svg>
```

- **Outline vs. Fill as a state pair** (never interchangeable):
  - **Outline:** default state in toolbars, list rows, inline text.
  - **Fill (solid):** active or selected state (active tab, toggled bookmark, liked heart).
  - Never render filled icons everywhere - it destroys the active-state signal.

---

## 4. Icons in RTL (`dir="rtl"`)

Mirror **only** icons tied to reading direction, using **one** flip mechanism per element (double flips cancel out):

| Flip (`rtl:-scale-x-100` / `scale: -1 1`) | Do Not Flip |
| --- | --- |
| Back/forward arrows, navigation chevrons | Logos and brand marks |
| Text alignment, list, indent glyphs | Checkmarks |
| Speaker and volume waves | Physical objects (clocks, cups, pencils) |
| Directional glyphs ("send", "reply") | Media playback icons (play/pause/skip stay LTR) |

For composite icons (e.g., base glyph + slash/badge), evaluate each part separately.

---

## 5. Images, Aspect Ratios & Logos

- **Reserve layout space:** Always set explicit `width`/`height` or **`aspect-ratio`** on images, videos, embeds, and inline SVGs to prevent layout shift.
- Use `object-fit: cover` carefully and provide a clean fallback state if an image fails to load.
- Never ship unverified broken image URLs or blank decorative placeholder boxes where real imagery belongs.
- **Image outlines:** Give content photos/screenshots a `1px` inset pure black/white outline (`oklch(0 0 0 / 0.1)` light, `oklch(1 0 0 / 0.1)` dark, `outline-offset: -1px`). Skip transparent artwork (logos, icons, illustrations).
- **Logos & brand marks:** Preserve aspect ratios, clear space, and light/dark monochrome variants. Never invent, recolor arbitrarily, or distort trademarked logos.
