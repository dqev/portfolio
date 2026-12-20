# States, Forms & Edge Cases

Rules for covering every UI state, handling forms and destructive actions safely, and stress-testing components against realistic and worst-case data.

---

## 1. Mandatory 5 States

Design, build, and inspect **all five states** on every interactive or data-driven view:

1. **Default / Populated:** Use realistic data (names, decimals, varied lengths, real dates) - not uniform `"Lorem ipsum"` or `"John Doe"`.
2. **Empty:** Distinguish *first-time empty* from *zero search/filter results*. Explain why it is empty and give a clear next action (e.g., `"Create project"` or `"Clear filters"`).
3. **Loading:** Match final content height/lines with skeletons to prevent layout shift. Lock resting button width and height when swapping labels or icons for spinners (stack with `grid-area: 1 / 1` or overlay the spinner while hiding the resting label with `visibility: hidden`); avoid flashing spinners on fast (`< 150-200ms`) requests and avoid heavy button motion.
4. **Error:** Explain calmly what went wrong and how to recover. Preserve user input - never wipe a filled form on error.
5. **Pending / Disabled / Success:** Guard against double-submits, keep progress and completion strings parallel (`"Saving changes..."` -> `"Changes saved"`), and roll back optimistic UI cleanly if a request fails.

---

## 2. Destructive Actions & Confirmation

- **Prefer Undo** for reversible actions (archiving, removing list items, moving rows).
- **Use confirmation dialogs** only for irreversible or high-stakes actions (deleting accounts, dropping data, cancelling active subscriptions).
- Label confirmation buttons with the **exact verb + object** (`"Delete project"` - never `"OK"`, `"Yes"`, or `"Confirm"`).
- For extreme actions, hold-to-confirm (`600-1200ms` linear fill, `150-200ms` ease-out cancel reset) or typed-name confirmation prevents accidental clicks.

---

## 3. Forms & Validation Timing

- Keep inline hints/help visible before errors happen when formatting matters (e.g., password rules, units).
- Validate on **blur or submit**, not angrily on the first keystroke.
- Enforce matching limits on both client and server.
- Handle **IME composition** cleanly: ignore `Enter` submit / shortcut triggers while `event.isComposing` is true.
- Escape rendered user input - never inject untrusted strings into raw HTML or SVG attributes.
- **Wrapped inputs & cards (`:focus-within`):** When an `<input>` sits inside a styled wrapper (icon prefix, search bar, scaled mobile input), draw the surface border and focus ring on the wrapper using `:focus-within` and keep the inner input transparent so focus outlines never shrink or clip.
- **Clipboard / copy feedback:** Use a lightweight copy-icon -> tick SVG morph inside a fixed-size slot (`opacity` + `scale(0.85 -> 1)`, `150-180ms var(--ease-out)`, no heavy motion, no button size change). Reset after `1500-2000ms`, announce `"Copied"` via `aria-live="polite"`, and clear the timeout on unmount or repeated clicks.

---

## 4. Edge-Case & Adversarial Stress Checklist

Test components against realistic extremes before shipping:

| Category | Cases to Test |
| --- | --- |
| **Text length** | 1-char labels, 500-char titles, multi-paragraph descriptions, unbroken URLs / hashes / emails |
| **Quantity** | `0`, `1`, `2`, `50`, `10,000+` items (paginate or virtualize large lists) |
| **Unicode & scripts** | Surrogate-pair emojis (never use `.charAt(0)` or `.slice(0, 1)` - use `Intl.Segmenter` or `Array.from()`), CJK characters, RTL strings, combining diacritics, mixed bidi text |
| **Numbers & dates** | `0`, negative values, huge numbers (`$1,234,567,890.00`), decimals, `null` / `undefined`, leap days, cross-timezone timestamps |
| **Media** | Missing avatars, broken image URLs, extreme wide/tall aspect ratios, slow network loads |
| **Containers** | Narrow sidebars (`240-320px`), split panes, mobile portrait/landscape, 200% & 400% zoom |
| **Environments** | Light & dark mode, `forced-colors: active`, `prefers-reduced-motion: reduce`, `dir="rtl"`, JS disabled (for content pages) |
| **Rapid interaction** | Double-clicks, rapid open/close toggling, reversing gestures mid-flight, `Escape` while opening |

---

## 5. Harnesses & Cleanup

- When exploring divergent layouts or inspecting all states, isolate temporary switcher/workbench routes under throwaway paths.
- Persist active state/variant in **URL search params** so links and screenshots reproduce exact states.
- **Delete throwaway harnesses, debug flags, and mock routes** once verified or promoted (unless explicitly kept).
