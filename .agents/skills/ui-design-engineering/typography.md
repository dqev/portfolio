# Typography

Rules for type scale, sizing, line-height, tracking, measure, wrapping, truncation, numerals, punctuation, underlines, form inputs, fonts, and bidi text.

---

## 1. Size Floors & Units

- **Body text:** Start at **`16px`** set in **`rem`** (never `px`) so browser font-size preferences still apply. Move off `16px` only for a concrete reason (small-running typeface, narrow column, dense pro tool).
- **Inputs & menus:** Start at `14px`, obeying the mobile input zoom rule below.
- **Captions:** Start at `13px`. Rarely drop below **`12px`**.
- **Prevent iOS Safari auto-zoom:** Never leave `<input>`, `<textarea>`, or `<select>` below **`16px`** on mobile. Two valid fixes:
  1. Size up on mobile (`text-base sm:text-sm`).
  2. Keep `font-size: 16px` and render smaller via `transform: scale(...)` inside a wrapper that draws the border/surface/focus ring (widen element by `calc(100% / scale)`, divide `line-height` by scale, pin `origin-left rtl:origin-right`).
- **Root font smoothing:** Apply `-webkit-font-smoothing: antialiased; -moz-osx-font-smoothing: grayscale;` **once on the root** (never per component), when matching the visual aesthetic.

---

## 2. Type Scale & Hierarchy

- Map heading levels to descending steps so a subordinate heading never overpowers its parent.
- Emphasis within the same role uses **one weight step up** (`400 -> 500`), not a random size change.
- A heading is never smaller than body text unless it is a deliberate overline.
- Deep levels that run out of size steps stay distinct via weight or letter-spacing.
- Name scale roles by use on team projects (`text-body-sm`) and centralize per-level heading styles rather than duplicating inline classes.
- Keep **<= 3 font families** per page (display, body, optional mono/outlier) with real bold/italic faces loaded.

---

## 3. Line-Height & Letter-Spacing

| Role | Line-Height (Unitless) | Letter-Spacing (`em`) |
| --- | --- | --- |
| Display (`>= 32px`) | `1.1` | `-0.01em` to `-0.02em` (up to `-0.03em` on large displays) |
| Headings (`>= 24px`) | `1.2-1.3` | `-0.01em` to `-0.02em` |
| Body copy | `1.5-1.6` | `0` |
| Caption / UI metadata | `1.4` | `0` |
| Uppercase label (`<= 14px`) | `1.25-1.4` | `+0.05em` |

- **Always use unitless `line-height`** (never `px` or `rem`) so it scales with `font-size`.
- **Tight line-height (`1.0-1.1`) is only for short 1-2 line headings.** Text wrapping to 3+ lines needs **`>= 1.4`**.
- **Always use `em` for `letter-spacing`** (never `px`).
- **Never disable kerning** (`font-kerning: none` is never a fix).

---

## 4. Measure (Line Length)

Cap long-form prose at **`60-75` characters per line**. Because `1ch` is the width of `0` (wider than average characters):
- `60-75` characters ~ **`45ch-60ch`**
- At `16px` body ~ **`420px-570px`** (font-dependent)
- Recheck the cap whenever the body font size changes.

---

## 5. Wrapping, Alignment & Truncation

- **`text-wrap: balance`** - short headings and short descriptions only. Never on paragraphs (Chromium ignores past 6 lines).
- **`text-wrap: pretty`** - safe on all paragraphs to prevent a lone orphan word on the last line.
- **`overflow-wrap: break-word`** - anywhere long words, URLs, or IDs can overflow.
- **`white-space: nowrap`** - labels and badges where wrapping breaks legibility.
- **Alignment:** Always `text-align: start` for UI text. Avoid `justify` in application UIs.
- **Single-line truncation** (requires all 3):
  ```css
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
  ```
- **Multi-line truncation** (requires all 4):
  ```css
  display: -webkit-box;
  -webkit-box-orient: vertical;
  -webkit-line-clamp: 3;
  overflow: hidden;
  ```
- **Never truncate critical information without a way back** (expand, focus/touch-accessible tooltip, or detail view).

---

## 6. Numerals & Variable Fonts / OpenType

- Apply **`font-variant-numeric: tabular-nums;`** to **timers, counters, prices, progress values, and numeric table columns** so digits share equal width and never jitter. Leave prose figures proportional.
- Prefer standard CSS properties over raw OpenType/variation strings (fallbacks ignore raw tags):
  - `font-weight: 650` (not `font-variation-settings: "wght" 650`)
  - `font-variant-numeric: tabular-nums` (not `font-feature-settings: "tnum" 1`)
  - `font-variant-numeric: slashed-zero` (not `font-feature-settings: "zero" 1`)
  - Leave `font-optical-sizing: auto` by default.
  - Reserve raw `font-variation-settings` / `font-feature-settings` only for custom axes/slots with no CSS property (e.g., `"GRAD"`, `"ss01"`, `"cv11"`).

---

## 7. Punctuation, Underlines & Selection

- Store text in **natural case**; apply uppercase/lowercase visually with `text-transform`.
- **Keyboard-only plain punctuation (strict preference):** Do **not** use em dashes, en dashes, curly quotes, single-character ellipsis, or any other non-keyboard symbols. Use standard keyboard ASCII characters only:
  - Plain hyphen `-` instead of em dash or en dash (or rewrite with commas, colons, or parentheses).
  - Straight quotes `"` and `'` instead of curly quotes.
  - Three dots `...` instead of a single ellipsis character.
  - Plain ASCII `x`, `->`, `<=`, `>=`, `~`, and `deg` instead of Unicode math, arrow, or degree symbols.
  - Keep `&nbsp;` / `&shy;` / `hyphens: auto` only as HTML/CSS layout utilities when genuinely required, never decorative non-keyboard characters in copy.
- **Underlines:** Prefer `text-underline-position: from-font` and `text-decoration-thickness: from-font` (or tuned `text-underline-offset` / `text-decoration-thickness`). **Do not set `text-decoration-skip-ink: none`.** On real underlines, only `text-decoration-color` animates reliably.
- **Selection:** Keep text selectable by default. **`user-select: none`** belongs strictly on drag handles, gesture controls, or hold-to-confirm buttons - never on layout roots, prose, or whole interfaces.
- **Form text styling:** Style hints via `::placeholder` and insertion bar via `caret-color`.
- **Decorative text:** Build drop caps, gradient text, outlines, and shadows in CSS so text stays selectable/searchable (not images). If `-webkit-text-stroke` draws internal lines on a variable font, switch to the static cut.
- **`text-box` trim (progressive enhancement):** Specify both edges (e.g., `text-box-trim: trim-both; text-box-edge: cap alphabetic;` or `trim-start cap text`).

---

## 8. Language, Bidi & Font Loading

- Always set `lang` on `<html>` (for quotes, hyphenation, pronunciation) and `dir` wherever direction changes.
- Long paragraphs (`3+` lines) align to their own script direction; short 1-2 line snippets follow surrounding UI direction (`text-align: start` with proper `lang`/`dir`).
- Wrap mixed-direction values (names, numbers, URLs inside RTL) in **`<bdi>`** - never reorder digits manually.
- Load fonts as **`woff2`** with `font-display: swap` (or `optional` for strict zero-shift body text) and metric-matched fallbacks (`size-adjust`, `ascent-override`, `descent-override`) to avoid reflow jumps.
