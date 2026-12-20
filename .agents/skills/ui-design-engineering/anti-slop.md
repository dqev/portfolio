# Anti-Slop Visual & Data Rules

Concrete rules for avoiding generic generated-UI patterns, keeping layouts distinct, and presenting honest data visualizations. For copy and AI writing tells, see [ai-detection.md](./ai-detection.md).

---

## 1. Visual Patterns to Avoid

| Slop Pattern | Do Instead |
| --- | --- |
| Purple-to-blue / neon fallback gradients on every hero or button | Pick a grounded, subject-appropriate palette with one restrained accent. |
| Three equal icon-box cards repeated in every section | Vary section rhythm (split view, comparison table, editorial prose, real screenshot, asymmetric grid, compact list). |
| Tracked uppercase eyebrow/kicker label above every heading | Reserve kickers for rare sections that need category context. |
| Defaulting blindly to one overused font (e.g., Inter for every project) | Choose a font pairing matched to the product domain and voice. |
| Glassmorphism / blurred translucent cards everywhere | Keep glass for floating overlays or sticky chrome over rich media. |
| Decorative floating status dots, fake "Live" pulses, or random glowing orbs | Only show live/status indicators backed by real system state. |
| Badge / pill spam around every noun, feature, or card corner | Use badges sparingly for real statuses, counts, or filter tags. |
| Empty placeholder SVG boxes or wobbly hand-drawn decorative blobs | Use real product UI, real photography, or crisp focused geometry. |
| Identical hero + 3-card + testimonial + CTA template across every page | Match page structure to the actual content and user goal. |

---

## 2. Hero, Nav & Above-the-Fold Restraint

- **One clear focal point above the fold:** headline, short supporting line, primary CTA (optional secondary), and real visual/product proof.
- **Top navigation discipline:** keep primary nav concise (typically 4-6 items + 1 primary action); don't crowd the header with duplicate links or oversized banners.
- **Footer restraint:** group links logically by real destinations; avoid dumping dead placeholder links or fake social icons.
- **Honest proof only:** never invent customer counts, star ratings, logos, "as seen in" bars, or testimonials. Leave mock/demo data labeled as mock.

---

## 3. Charts & Data Visualization Honesty

- **Start bar charts at zero:** never truncate bar-chart Y-axes to exaggerate small differences. (Line charts may use a tighter range only when the axis is labeled and scaled honestly.)
- **Label directly when possible:** place series names and key values next to lines/bars instead of forcing eye-jumps to distant legends.
- **Colorblind-safe series:** distinguish lines/segments with contrast, dash/shape patterns, or direct labels - never color alone.
- **Tabular numbers & alignment:** apply `font-variant-numeric: tabular-nums` on axis ticks, tooltips, and numeric summaries; right-align numeric table columns.
- **No decorative 3D or fake chart clutter:** omit heavy drop shadows, rainbow fills, 3D tilt, and redundant gridlines.

---

## 4. Quick Anti-Slop Scan

- [ ] No fallback purple/neon gradients, glass-on-everything, or random glowing blobs/dots.
- [ ] Not every section is a 3-equal-card icon grid or carries an uppercase eyebrow label.
- [ ] Font pairing fits the product (not defaulted without thought).
- [ ] Badges/pills and status indicators reflect real state only.
- [ ] Hero has one clear primary action and fits cleanly above the fold on desktop and mobile.
- [ ] Charts start bars at `0`, use tabular numbers, and distinguish series without color alone.
- [ ] Zero fabricated metrics, fake testimonials, or broken placeholder boxes.
