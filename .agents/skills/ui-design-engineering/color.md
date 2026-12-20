# Color & Dark Mode

Rules for OKLCH color systems, ramps, semantic token naming, contrast measurement, dark mode, gradients, and increased-contrast preferences.

---

## 1. Color Format & Gamut

- Author palettes and ramps in **`oklch(L C H / alpha)`** (lightness `0-1`, chroma `0-~0.4`, hue `0-360`). Alpha uses a **slash**, never a comma.
- **Declaration order for wide gamut:** Write the sRGB fallback first, then override with vivid `oklch()` / Display P3 inside `@media (color-gamut: p3)`.
- Never compute ramps by hand or eye - use a perceptual color library (`culori`, `colorjs.io`, `chroma.js`) interpolating in **`oklab`** (never sRGB, which creates muddy mid-steps).

---

## 2. Palette Ramp & Neutral Rules

- **Steady lightness:** Step in **OKLCH `L`** (not HSL). Finer at the light end (`50-200`: `0.04-0.05` apart); mid-ramp `0.07-0.10` apart.
- **No dead steps:** Adjacent steps `< 0.03` apart in OKLCH `L` are indistinguishable - drop one.
- **No near-duplicate colors:** Two colors within **`0.02` OKLab Delta E** are one drifted color - keep the dominant one and retire the other (never average them).
- **Chroma curve:** Peak vividness in the middle; taper near pure white and pure black. Stop both ends short of pure `#000`/`#fff` for softer UI ramps.
- **Neutral tinting (optional):** Chroma **`0.005-0.02`** at the accent hue. Hold one neutral hue consistently across the entire ramp (never warm gray borders on cool gray backgrounds). Never generate fewer neutral steps than accent steps.
- **Multi-hue parity:** Match OKLCH `L` **exactly** across hues at the same step; match chroma *proportionally* to each hue's max gamut (yellows/cyans peak lower than reds/blues).
- **Brand color placement:** Put brand fills on the solid-fill step (`600` / `9`). If a bright brand color fails contrast with white text (e.g., white on `#3b82f6` = `3.68:1`), never silently darken the brand - place it where it lands (`500`) and use a darker step (`600`) for interactive fills.
- **Status hues:** Keep every status hue (`danger`, `warning`, `success`, `info`) **>= `15deg` OKLCH hue** away from the accent hue. Colors within `15deg` read as the same color. If brand is red, distinguish destructive actions structurally (e.g., outlined + icon).
- **Cultural checks:** Verify status meanings for shipped locales (e.g., red = gain / green = loss in Chinese financial UIs). Use per-locale tokens when needed.

---

## 3. Token Naming (3 Tiers)

1. **Tier 1 - Primitives:** Named by hue + step (`--neutral-200`, `--blue-600`). **Never use directly in components.**
2. **Tier 2 - Semantics:** Named by role (`--color-bg-surface`, `--color-text-secondary`, `--color-border`, `--color-accent-solid`). **Only tier components reference.**
3. **Tier 3 - Component overrides:** Only for intentional, documented exceptions (`--color-button-danger-bg`). If you have 20, the semantic tier is missing roles.

- Keep **`separator`** (divides content) and **`border`** (encloses controls) distinct.
- Pick **one vocabulary word per concept** and never mix:
  - Foreground: `text` (not `fg`/`foreground`/`content`/`ink`)
  - Background: `bg` (not `background`/`fill`)
  - Edge: `border` (not `stroke`/`outline`/`line`)
  - Brand: `accent` (not `primary`/`brand`/`theme` interchangeably - avoids colliding `--color-primary` with `--color-text-primary`)
- Grammar:
  - Neutral: `--color-{bg|text|border}-{variant}-{state}`
  - Accent/status: `--color-{accent|danger|...}-{subtle|border|solid|text}-{state}`
- Avoid anti-pattern names: `--color-blue-button`, `--color-sidebar-gray`, `--color-light-gray`, `--color-text-2`, `--color-gray-hover`.
- In Tailwind v4 `@theme`: leave `@theme` **without `inline`** so runtime `.dark` overrides outside `@theme` take effect cleanly.

---

## 4. Color Usage

- **One color, one meaning** (do not reuse status/semantic colors decoratively).
- Fill **one** primary action per view; keep peers neutral; put accent color on the button background, not just label text (accent text on neutral reads as a link).
- **Never convey meaning by color alone** - pair with icons, text labels, or patterns.
- **Gradients:**
  - Prefer **`in oklab`** (even brightness default) or **`in oklch shorter hue`** (vivid polar arc without muddy gray dead zone between opposite hues).
  - Avoid text on gradients; if unavoidable, measure the worst region or add a scrim.
  - Prevent 8-bit banding by widening contrast, shrinking area, or adding subtle noise texture.

---

## 5. Contrast Standards (WCAG 2.2 AA + APCA)

Measure foreground against the **actual rendered background** (including translucent overlays, images, `color-mix()`, and opacity modifiers - never raw declarations).

**Mandatory ship gate - WCAG 2.2 AA:**
| Element | AA | AAA |
| --- | --- | --- |
| Normal text | **`4.5:1`** | `7:1` |
| Large text (`>= 24px` or `>= 18.67px` bold) | **`3:1`** | `4.5:1` |
| UI components & graphical objects | **`3:1`** | - |

**Supplemental perceptual check - APCA (`|Lc|`, critical for dark mode & saturated tints):**
| Element | Minimum | Preferred |
| --- | --- | --- |
| Body text (blocks/columns) | **Lc 75** | **Lc 90** |
| Non-body text (labels, headings) | **Lc 60** | - |
| Large text (`>= 36px` regular / `>= 24px` bold) | **Lc 45** | - |
| Fine-detail / outline icons | **Lc 45** | - |
| Solid icons & UI components | **Lc 30** | - |
| Placeholders / disabled hint | Aim **Lc 30** | - |
| Dividers / subtle edges | **Lc 15** | - |

- **Fixing failing pairs:** Adjust **lightness first** (hold hue & saturation), then reduce chroma if pushed out of gamut. Near mid-lightness (`OKLCH L ~ 0.75`), even pure black only reaches ~Lc 60 - move the background closer to an extreme for body text.
- **Text polarity:** WCAG 2 neutral crossover is near **`56%` OKLCH lightness** (`oklch(65% 0 0)`: black ~ `6.49:1`, white ~ `3.23:1`). Always measure colored pairs directly.

---

## 6. Dark Mode

- **Never invert the light ramp.** Swap semantic roles first, then:
  1. **Lower chroma/vividness** slightly so accents don't vibrate on dark surfaces.
  2. **Widen the dark end** so elevated panels remain distinguishable.
  3. **Use subtle background steps + faint white rings (`oklch(1 0 0 / 0.08-0.13)`)** instead of heavy black drop shadows.
  4. **Remeasure every contrast pair** separately in light and dark modes (APCA scores mirrored polarities differently).
- **Pick exactly ONE theme-switching mechanism** per app - never mix media queries and `.dark` classes:
  - `prefers-color-scheme` alone (no manual toggle)
  - `.dark` class (for user-overridable toggles)
  - `light-dark()` with `color-scheme: light dark` (class toggles must update `color-scheme` too)
- Avoid slow staggered theme transitions across hundreds of cards - swap colors cleanly in one frame.

---

## 7. Increased Contrast (`prefers-contrast: more`)

- Give **light and dark** modes **separate** `@media (prefers-contrast: more)` blocks - never one shared block (darkening text on dark backgrounds ruins contrast).
- Widen the lightness gap to the background by **at least `0.15` OKLCH `L`** over defaults, aiming for **Lc 90** on body copy.
- Strengthen borders, focus rings, and muted labels.
