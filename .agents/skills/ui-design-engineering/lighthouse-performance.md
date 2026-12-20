# Lighthouse Performance 100 (Zero Visual Change)

Workflow for reaching a Lighthouse Performance score of `100` on both mobile and desktop (median of 3 production runs) without altering the signed-off design, interactions, or other Lighthouse scores. For Core Web Vitals rules and CLS prevention, see [performance.md](./performance.md) and [seo.md](./seo.md).

## Inputs

Ask the user for these if they are not provided:

- **Site:** `<deployed URL, or build + serve commands>`
- **Key pages:** `<paths>`
- **Interactions that must keep working:** `<e.g. nav menu, signup form, checkout>`

## Goal

A Lighthouse Performance score of 100 on both mobile and desktop, as the **median of 3 runs** against a production build or the deployed URL (dev-server numbers are meaningless).

The design is signed off, so the site must look and behave exactly as it does now: a faster site that looks different is a failure. Accessibility, Best Practices and SEO scores must not drop.

Keep going until both medians are 100 or everything left needs the user's decision.

## Setup

### Speed check: `lh.sh`

Needs Node, `jq`, and Chrome.

```bash
#!/usr/bin/env bash
set -e; URL=$1; mkdir -p .lh
for f in mobile desktop; do
  for i in 1 2 3; do
    npx -y lighthouse@latest "$URL" --only-categories=performance --quiet \
      --chrome-flags="--headless=new" --output=json --output-path=.lh/$f-$i.json \
      $([ $f = desktop ] && echo --preset=desktop)
  done
  echo "$f median: $(for i in 1 2 3; do jq '.categories.performance.score*100|round' .lh/$f-$i.json; done | sort -n | sed -n 2p)"

done
echo "--- mobile fixes, biggest first ---"
jq -r '[.audits[] | select(.score!=null and .score<1 and .metricSavings!=null)]
  | sort_by(-((.metricSavings.LCP//0)+(.metricSavings.FCP//0)+(.metricSavings.TBT//0)))
  | .[] | "\(.id)  \(.metricSavings)  \(.title)"' .lh/mobile-3.json
```

### Design lock: `design-lock.spec.ts`

Install with:

```bash
npm i -D @playwright/test && npx playwright install chromium
```

Put every key page in `PAGES`:

```ts
import { test, expect } from '@playwright/test';
test.use({ baseURL: process.env.URL });
const PAGES = ['/'];
const VIEWPORTS = [{ width: 390, height: 844 }, { width: 1440, height: 900 }];

for (const path of PAGES) for (const vp of VIEWPORTS) {
  test(`${path} @ ${vp.width}`, async ({ page }) => {
    await page.setViewportSize(vp);
    await page.goto(path, { waitUntil: 'networkidle' });
    // Scroll to trigger lazy content, then wait for fonts and images.
    await page.evaluate(async () => {
      for (let y = 0; y < document.body.scrollHeight; y += 400) {
        window.scrollTo(0, y); await new Promise(r => setTimeout(r, 100));
      }
      window.scrollTo(0, 0);
      await document.fonts.ready;
      await Promise.all([...document.images].map(i => i.complete ? 0 : new Promise(r => { i.onload = i.onerror = r; })));
    });
    await expect(page).toHaveScreenshot({ fullPage: true, animations: 'disabled', maxDiffPixelRatio: 0.001 });
  });
}
```

### Before changing anything

1. Record the baseline with `URL=<url> npx playwright test design-lock.spec.ts --update-snapshots`, then run it again **without** the flag. If it fails on the unchanged site, something on the page is non-deterministic (carousel, video, date). Mask only that element, note it, and re-record.
2. Commit the baseline. From here on it is fixed: don't update, loosen, or delete it. A failing lock means your change altered the design.
3. Run one full Lighthouse report (all categories) and `./lh.sh <url>`, and save both results at the top of `PERF.md`. That file is your log for the whole task.

## Research the stack

Find the framework or platform and its exact version from the lockfile or config. Read its official performance guidance for that version, and the host's docs, and note what applies in `PERF.md` with links.

- Prefer the framework's built-in options over hand-written fixes.
- Ignore advice written for other versions.

## Loop

1. Run `./lh.sh <url>`, take the top item, and read its `details` in `.lh/mobile-3.json`.
2. Apply **one** fix and rebuild. One at a time, so you know what each change did.
3. Run the design lock and check the listed interactions. If either fails, fix or revert.
4. Run `./lh.sh` again. Scores vary by a point or two between runs, so keep the fix if the median score or the metric it targeted improved and nothing regressed. Commit as `perf: <fix> (mobile 74->88)`. Otherwise revert. Either way, add a line to `PERF.md`.
5. If three fixes in a row fail, stop guessing: record a trace, read `lcp-phases-insight`, re-check the docs, and change approach.

## Constraints

- **Nothing visible changes:** fonts, colors, spacing, copy, images, animations and features stay as they are.
- **Fonts:** keep the same fonts. Self-hosting, subsetting and preloading them is fine, with fallback metric overrides so nothing shifts.
- **Images:** recompressing to AVIF or WebP at the same displayed size is fine. If the lock fails, raise the quality until it passes.
- **No gaming Lighthouse:** it must get the same page real visitors get. No user-agent detection, and no holding content back until after measurement.
- **Third-party scripts:** may be deferred only if they still do their job. Delaying analytics or consent until interaction changes what they record, so ask the user first.
- **Framework use:** use documented framework options, not workarounds. Major-version upgrades need the user's approval.

## Finish

- **Done:** both medians are 100, the design lock is green, and the other category scores are no lower than baseline. If the site is deployed, also report the real PageSpeed score for `strategy=mobile` and `strategy=desktop`, and explain any gap from the local result:

  ```bash
  curl -s "https://www.googleapis.com/pagespeedonline/v5/runPagespeed?url=$URL&strategy=mobile" | jq '.lighthouseResult.categories.performance.score'
  ```

- **Stuck:** if what's left would change the design or needs the user's decision, stop and list each blocker with its cost in points and the options.
- **End `PERF.md` with a summary:** scores before and after, each kept fix and what it gained, anything masked in the design lock, and any open blockers.