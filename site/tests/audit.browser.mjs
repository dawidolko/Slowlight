/*
 * Opens every page of the built site in a real browser: axe in both colour
 * schemes, no sideways scroll from 320 px, no error in the console. With a
 * folder it also saves pictures of the pages for a person to look at.
 * Usage: CHROME=<path> node tests/audit.browser.mjs [folder] [only,these,paths]
 */
import { mkdirSync, readFileSync } from 'node:fs'
import { createRequire } from 'node:module'
import { join } from 'node:path'
import { dist, launch, serve } from './serve.mjs'

const axe = readFileSync(createRequire(import.meta.url).resolve('axe-core/axe.min.js'), 'utf8')
const [folder, only] = process.argv.slice(2)
const map = readFileSync(join(dist, 'sitemap.xml'), 'utf8')
const all = [...map.matchAll(/<loc>https:\/\/slowlight\.dawidolko\.pl([^<]*)</g)].map(([, path]) => path)
const paths = only ? only.split(',') : all
const { base, close } = await serve()
const browser = await launch()
const problems = []

async function open(options, path) {
  const context = await browser.newContext(options)
  await context.addInitScript(() => sessionStorage.setItem('slowlight-day', 'played'))
  const page = await context.newPage()
  page.on('pageerror', (error) => problems.push(`${path}: ${error.message}`))
  page.on('console', (message) => message.type() === 'error' && problems.push(`${path}: ${message.text().slice(0, 200)}`))
  await page.goto(base + path, { waitUntil: 'load' })
  await page.waitForTimeout(300)
  return { context, page }
}

for (const path of paths)
  for (const colorScheme of ['light', 'dark']) {
    const { context, page } = await open({ viewport: { width: 320, height: 640 }, colorScheme, reducedMotion: 'reduce', bypassCSP: true }, path)
    const wide = await page.evaluate(() => document.documentElement.scrollWidth)
    if (wide > 320) problems.push(`${path} ${colorScheme}: ${wide} px wide at 320 px`)
    await page.addScriptTag({ content: axe })
    const found = await page.evaluate(async () => {
      const { violations } = await axe.run(document, { runOnly: ['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa', 'wcag22aa', 'best-practice'] })
      return violations.map(({ id, nodes }) => `${id}, ${nodes.length} times, first ${nodes[0].target}`)
    })
    problems.push(...found.map((text) => `${path} ${colorScheme}: ${text}`))
    await context.close()
  }

if (folder) {
  mkdirSync(folder, { recursive: true })
  const pictures = only ? paths : ['/', '/pl/', '/wallpapers/', '/wallpapers/rain/', '/install/', '/how-it-stays-light/', '/write-your-own/', '/faq/', '/compare/', '/settings/']
  for (const path of pictures)
    for (const width of [1440, 1920, 768, 390]) {
      const { context, page } = await open({ viewport: { width, height: width === 390 ? 844 : width === 768 ? 1024 : 900 } }, path)
      const name = join(folder, `${path.replaceAll('/', ' ').trim().replaceAll(' ', '-') || 'home'}-${width}`)
      await page.waitForSelector('[data-stage] canvas.shown', { state: 'attached', timeout: 8000 }).catch(() => {})
      await page.waitForTimeout(700)
      await page.screenshot({ path: `${name}.png` })
      await page.evaluate(async () => {
        for (let y = 0; y < document.body.scrollHeight; y += 600) {
          scrollTo(0, y)
          await new Promise((ready) => setTimeout(ready, 60))
        }
        scrollTo(0, 0)
      })
      await page.screenshot({ path: `${name}-full.png`, fullPage: true })
      await context.close()
    }
}
await browser.close()
close()
console.log(problems.join('\n') || `${paths.length} pages, nothing found`)
process.exit(problems.length ? 1 : 0)
