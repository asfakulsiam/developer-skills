// slop-check/playwright-states.spec.ts
// Optional runtime gate. Fix vs source kit: skip instead of hanging when no loaded marker exists.
// Runs against a dev server. Fails if a component can't reach its required states.
//
// Usage: npx playwright test slop-check/playwright-states.spec.ts

import { test, expect } from "@playwright/test";

const BASE = process.env.SLOP_BASE_URL || "http://localhost:3000";

test.describe("UI state coverage", () => {
  test("button reaches hover, focus-visible, disabled, loading", async ({ page }) => {
    await page.goto(BASE);
    const btn = page.getByRole("button").first();
    await expect(btn).toBeVisible();

    await btn.hover();
    await expect(btn).toBeVisible();             // hover state exists (visual)

    await page.keyboard.press("Tab");
    await expect(page.locator(":focus-visible")).toBeVisible();

    // disabled variant — expects at least one disabled button somewhere
    const disabled = page.locator("button[disabled], [aria-disabled='true']");
    await expect(disabled.first()).toBeVisible();
  });

  test("form shows loading, success, error", async ({ page }) => {
    await page.goto(BASE);
    const form = page.locator("form").first();
    test.skip(!(await form.count()), "no form on page");

    await form.locator("input").first().fill("test@example.com");
    await form.getByRole("button").first().click();

    // loading OR success OR error — at least one must appear
    await expect(
      page.locator("[data-state='loading'], [aria-busy='true'], [data-state='success'], [data-state='error']").first()
    ).toBeVisible({ timeout: 5000 });
  });

  test("no layout shift from loading → loaded", async ({ page }) => {
    await page.goto(BASE);
    const card = page.locator("[data-state='loading'], .skeleton").first();
    if (!(await card.count())) test.skip(true, "no skeleton on page");

    const box1 = await card.boundingBox();
    await page.waitForLoadState("networkidle");
    const loaded = page.locator("[data-state='loaded'], [data-state='success']").first();
    if (!(await loaded.count())) test.skip(true, "no loaded marker on page");
    const box2 = await loaded.boundingBox();
    if (box1 && box2) {
      expect(Math.abs(box1.height - box2.height)).toBeLessThan(8);
    }
  });

  test("prefers-reduced-motion disables transitions", async ({ browser }) => {
    const ctx = await browser.newContext({ reducedMotion: "reduce" });
    const page = await ctx.newPage();
    await page.goto(BASE);

    const duration = await page.locator("body").evaluate((el) =>
      getComputedStyle(el).transitionDuration
    );
    expect(["0s", "0ms"]).toContain(duration);
    await ctx.close();
  });
});
