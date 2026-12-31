/*
 * The switch between the light and the dark theme: the first visit follows the
 * system, a choice is kept on every page and in both languages, and a page
 * never shows the other theme first. With a folder it saves pictures.
 * Usage: CHROME=<path> node tests/theme.browser.mjs [folder]
 */
import { mkdirSync, readFileSync } from 'node:fs'
import { createRequire } from 'node:module'
import { join } from 'node:path'
import { launch, serve } from './serve.mjs'

const axe = readFileSync(createRequire(import.meta.url).resolve('axe-core/axe.min.js'), 'utf8')
const [folder] = process.argv.slice(2)
if (folder) mkdirSync(folder, { recursive: true })
const { base, close } = await serve()
const browser = await launch()
const problems = []
const expect = (truth, text) => {
  console.log(`${truth ? 'ok  ' : 'FAIL'} ${text}`)
  if (!truth) problems.push(text)
}
const other = { light: 'dark', dark: 'light' }
const paper = { light: 'rgb(255, 255, 255)', dark: 'rgb(21, 19, 22)' }
const bar = { light: '#ffffff', dark: '#151316' }
const button = '[data-theme-switch]'

/* Everything that has to agree about the theme. */
async function shows(page, theme) {
  const now = await page.evaluate(() => ({
    theme: document.documentElement.dataset.theme,
    scheme: getComputedStyle(document.documentElement).colorScheme,
    meta: document.querySelector('meta[name=color-scheme]').content,
    page: getComputedStyle(document.body).backgroundColor,
    bars: [...document.querySelectorAll('meta[name=theme-color]')].map((meta) => meta.content),
    pressed: document.querySelector('[data-theme-switch]').ariaPressed,
  }))
  const right =
    [now.theme, now.scheme, now.meta].every((one) => one === theme) &&
    now.page === paper[theme] &&
    now.bars.every((one) => one === bar[theme]) &&
    now.pressed === String(theme === 'dark')
  if (!right) console.log(now)
  return right
}

const oneRow = (page) =>
  page.evaluate(() => {
    const parts = [...document.querySelectorAll('.top > :is(a, button), .tools > :is(a, button)')].filter((one) => one.checkVisibility()).map((one) => one.getBoundingClientRect())
    const middles = parts.map(({ top, height }) => top + height / 2)
    return Math.max(...middles) - Math.min(...middles) < 2
  })

async function audit(page) {
  await page.addScriptTag({ content: axe })
  return page.evaluate(async () => {
    const { violations } = await axe.run({ exclude: '.a11yp__size' }, { runOnly: ['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa', 'wcag22aa', 'best-practice'] })
    return violations.map(({ id, nodes }) => `${id} at ${nodes[0].target}`)
  })
}

for (const system of ['light', 'dark'])
  for (const width of [320, 360, 390, 1440]) {
    const name = `${system} system, ${width}`
    const context = await browser.newContext({ colorScheme: system, reducedMotion: 'reduce', bypassCSP: true, viewport: { width, height: 844 } })
    const page = await context.newPage()
    page.on('pageerror', (error) => problems.push(`${name}: ${error.message}`))
    await page.goto(base)
    expect(await shows(page, system), `${name}: the first visit follows the system`)
    await page.emulateMedia({ colorScheme: other[system] })
    await page.waitForFunction((theme) => document.documentElement.dataset.theme === theme, other[system], { timeout: 5000 }).catch(() => {})
    expect(await shows(page, other[system]), `${name}: it follows a change of the system too`)
    await page.emulateMedia({ colorScheme: system })
    await page.waitForFunction((theme) => document.documentElement.dataset.theme === theme, system, { timeout: 5000 }).catch(() => {})
    const box = await page.locator(button).boundingBox()
    expect(box.width >= 44 && box.height >= 44, `${name}: the switch is ${box.width} by ${box.height} px`)
    expect(await oneRow(page), `${name}: the header stays in one row`)
    await page.focus(button)
    await page.keyboard.press('Space')
    expect(await shows(page, other[system]), `${name}: the space bar switches`)
    await page.keyboard.press('Enter')
    expect(await shows(page, system), `${name}: Enter switches back`)
    const ring = await page.locator(button).evaluate((one) => getComputedStyle(one).outlineStyle)
    expect(ring === 'solid', `${name}: the focus is visible`)
    await page.click(button)
    await page.reload()
    expect(await shows(page, other[system]), `${name}: a reload keeps the choice`)
    for (const [path, label] of [['/faq/', 'Dark theme'], ['/pl/', 'Ciemny motyw']]) {
      await page.goto(base + path)
      expect(await shows(page, other[system]), `${name}: ${path} keeps the choice`)
      expect(await page.getByRole('button', { name: label, exact: true }).isVisible(), `${name}: ${path} names the switch "${label}"`)
      expect(await oneRow(page), `${name}: ${path} has a header of one row`)
    }
    for (const [open, path] of [['.a11yp__toggle', '/'], ['.supb__toggle', '/faq/'], ['[data-use]', '/'], [width < 833 ? '.menu-button' : '.support-button', '/pl/']]) {
      await page.goto(base + path)
      await page.click(open)
      const found = await audit(page)
      expect(!found.length, `${name}, switched: ${open} open passes axe${found.map((one) => `; ${one}`)}`)
      if (folder) await page.screenshot({ path: join(folder, `${other[system]}-${width}-${open.replaceAll(/[^a-z]+/g, '-')}.png`) })
    }
    await context.close()
  }

/* The theme has to be there when the body begins, before anything can be painted. */
for (const system of ['light', 'dark']) {
  const context = await browser.newContext({ colorScheme: system, reducedMotion: 'reduce' })
  await context.addInitScript(() => {
    new MutationObserver((_, observer) => {
      if (!document.body) return
      globalThis.first = document.documentElement.dataset.theme ?? 'none'
      observer.disconnect()
    }).observe(document, { childList: true, subtree: true })
  })
  const page = await context.newPage()
  await page.goto(`${base}/faq/`)
  await page.click(button)
  for (const path of ['/', '/pl/faq/', '/wallpapers/rain/', '/settings/', '/404.html']) {
    await page.goto(base + path)
    const first = await page.evaluate(() => globalThis.first)
    expect(first === other[system], `${system} system, ${other[system]} chosen: ${path} begins ${first}`)
  }
  await context.close()
}

/* Without a script the system decides, and there is no button that does nothing. */
for (const system of ['light', 'dark']) {
  const context = await browser.newContext({ colorScheme: system, javaScriptEnabled: false })
  const page = await context.newPage()
  await page.goto(`${base}/faq/`)
  expect(!(await page.isVisible(button)), `${system} system, no script: no switch`)
  await context.close()
}

await browser.close()
close()
console.log(problems.length ? `${problems.length} problems` : 'the theme follows the visitor')
process.exit(problems.length ? 1 : 0)
