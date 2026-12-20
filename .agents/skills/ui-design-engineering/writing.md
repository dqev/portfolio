# Copy, UX Writing & Localization

Rules for voice, tone, button/link labels, error messages, empty states, placeholders, consistency, and internationalization.

---

## 1. Voice, Tone & Plain Keyboard Symbols

- **Plain keyboard characters only (strict preference):** Do not use em dashes, en dashes, curly quotes, ellipsis glyphs, or any non-keyboard symbols. Use a plain hyphen (`-`), straight quotes (`"` and `'`), three dots (`...`), commas, colons, or parentheses instead.
- Respect a deliberate brand voice - flag departures from plain language only when they create **inconsistency**, **ambiguity**, **translation risk**, or a **tone mismatch for the stakes**.
- Match tone to stakes:
  - **Success, onboarding, empty states:** Warm, can be light.
  - **Routine actions, settings:** Neutral, minimal.
  - **Errors, destructive confirmations:** Calm, plain, zero playfulness.
  - **Data loss, security:** Serious, explicit.
- Write **`"you"`** in instructional copy - never `"the user"`.
- **Avoid `"we"` in error messages** (reads as deflection). Prefer `"Unable to load content. Check your connection and try again."`

---

## 2. Labels, Buttons & Links

- Start button labels with a clear **verb naming the exact outcome** (`"Save changes"`, `"Delete project"`, `"Send invite"` - not `"Submit"`, `"OK"`, or `"Click here"`).
- Make link text meaningful out of context (not `"Read more"` everywhere).
- Pick **one consistent vocabulary** across multi-step flows: e.g., `"Get started"` to enter, `"Continue"` **or** `"Next"` (never both) to advance, `"Done"` to finish.
- Keep in-progress and completion strings parallel: `"Saving changes..."` -> `"Changes saved"`, `"Uploading..."` -> `"Uploaded"`.
- Flag synonyms only when the same concept is named two different ways in the same product.
- Keep capitalization consistent (typically sentence case unless house style specifies otherwise).

---

## 3. Errors, Empty States & Placeholders

- **Errors:** State what happened, why (if helpful), and the concrete next step. Never blame the user or show raw stack traces/codes alone.
- **Empty states:** Explain what belongs in the view and provide the primary action to populate or reset it.
- **Placeholders:** Show **example format** (e.g., `name@example.com`), never instructions or field labels.

---

## 4. Internationalization (i18n) & Formatting

- **Expect `30-50%` text expansion** (e.g., German, French, Finnish). Never lock buttons, badges, tabs, or nav items to tight fixed pixel widths.
- **Never concatenate translated fragments** - use full message templates with named placeholders.
- **Proper pluralization:** Use **ICU MessageFormat** or `Intl.PluralRules` - never `count === 1 ? "item" : "items"`.
- **Locale-aware formatting:** Use `Intl.DateTimeFormat`, `Intl.NumberFormat`, and `Intl.ListFormat` for dates, times, numbers, currencies, and lists.
- **RTL & bidi:** Support `dir="rtl"` via logical CSS properties, wrap mixed-direction values in `<bdi>`, and verify cultural color/symbol meanings for shipped locales.
