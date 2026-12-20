# Accessibility

Rules for semantic HTML, ARIA, keyboard interaction models, focus management, screen readers, forms, zoom/reflow, forced-colors mode, and drag alternatives.

---

## 1. Four Rules of ARIA

1. **Use native HTML first:** If `<button>`, `<a href>`, `<input>`, `<select>`, or `<dialog>` provides the behavior, use it instead of repurposing a `<div>` or `<span>` with ARIA.
2. **Preserve native semantics:** Don't override an element's native role unless strictly required.
3. **Full keyboard model:** Every interactive ARIA control must implement its complete keyboard behavior (`Enter`, `Space`, `Escape`, arrow keys as appropriate) and states.
4. **Accessible name:** Every interactive element must have a programmatic accessible name (visible label, `<label>`, `aria-label`, or `aria-labelledby`).

---

## 2. Links vs. Buttons

- **`<a href>`:** Navigation (goes somewhere or changes the URL). Must support Cmd/Ctrl/middle-click, right-click, and copy-link.
- **`<button type="button">`:** Triggers an action (save, delete, open modal, toggle state).
- **Never** use `<div onClick>` or `<span onClick>`.

---

## 3. Keyboard Navigation & Focus Management

- **Visible `:focus-visible` ring:** Always keep a focus indicator with **`>= 3:1` contrast** against adjacent surfaces. Never write `outline: none` without a visible replacement.
- **Forced-colors mode:** Ensure focus rings and shadow-only card edges remain visible under `@media (forced-colors: active)` (use `border: 1px solid transparent` beside shadow rings, and system outline keywords where appropriate).
- **Modals & dialogs:**
  - Trap keyboard focus inside while open.
  - Set background content **`inert`** (don't rely on `aria-hidden` alone - tabbable background elements remain reachable).
  - Close reliably on **`Escape`** (even mid-animation).
  - Restore focus to the triggering element on close.
- **Composite widgets** (tabs, toolbars, radio groups, menus): Implement **roving `tabindex`** (`0` on active item, `-1` on peers) with arrow-key movement.
- **Skip link:** Provide a `"Skip to main content"` link on layouts with repeated navigation chrome.
- **SPA route changes:** Manage focus or announce route transitions so assistive tech knows navigation occurred.
- **Drag alternatives:** Every drag-and-drop or swipe-to-dismiss interaction must have a single-pointer/keyboard equivalent (close button, menu item, move up/down buttons).

---

## 4. Screen Readers, Images & Icons

- **Live regions:** Use `aria-live="polite"` for status updates, toasts, and save confirmations; use `aria-live="assertive"` / `role="alert"` sparingly for urgent errors.
- **Images:** Informative images need meaningful `alt`; decorative images use `alt=""`.
- **Icons:** Decorative icons use `aria-hidden="true"`. Standalone icon-only buttons require an explicit `aria-label` (or visually hidden text).
- **Media:** Provide captions/transcripts for meaningful audio and video content.

---

## 5. Forms & Validation

- Every input must have a programmatic `<label>` (never rely on `placeholder` as a label).
- Associate inline help text and errors with **`aria-describedby`**.
- Set **`aria-invalid="true"`** when an input fails validation.
- Use standard **`autocomplete`** attributes for personal, address, auth, and payment fields.
- Prefer validating on blur or submit (with clear error summaries/messages) instead of disabling submit silently without telling users what is missing.

---

## 6. Zoom, Reflow & Timed UI

- **200% text resize:** No clipped, overlapped, or unreadable text.
- **400% zoom (`320px` CSS width):** Content reflows cleanly without two-dimensional scrolling (except inherently 2D content such as data tables or maps inside scrollable containers).
- **Timed UI:** Auto-dismissing toasts or banners must pause on hover/focus or provide a way to extend/dismiss cleanly.
- **Reduced motion & contrast:** Gate spatial motion behind `prefers-reduced-motion`, preserve subtle opacity fades (`100-200ms`), and support `prefers-contrast: more` and `prefers-reduced-transparency: reduce`.

---

## 7. Criteria vs. Conventions (Severity Boundaries)

- **Hard failure (`HIGH`):** Violating a concrete WCAG 2.2 Level A/AA criterion, blocking a task for keyboard/screen-reader/zoom/mobile users, missing accessible name on a control, unreadable contrast, missing focus ring, trapped/lost focus, or `<24x24px` target.
- **Recommended improvement (never `HIGH` by itself):** AAA criteria (`7:1` contrast, `44x44px` target size when `24x24px` passes), single-`<h1>` outline heuristics, `44px` touch / `40px` desktop target upgrades, and preferring submit-validation over disabled buttons.
