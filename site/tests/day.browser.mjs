/*
 * The day that plays by itself on the first visit: it runs once, comes back to
 * the real hour, stops at the first touch, and never starts with reduced motion.
 * Usage: CHROME=<path> node tests/day.browser.mjs [folder for the frames]
 */
import { mkdirSync } from 'node:fs'
import { join } from 'node:path'
import { launch, serve } from './serve.mjs'

const [folder] = process.argv.slice(2)
const { base, close } = await serve()
const browser = await launch()
const problems = []
const expect = (truth, text) => {
  console.log(`${truth ? 'ok  ' : 'FAIL'} ${text}`)
  if (!truth) problems.push(text)
}
const minutes = (clock) => clock.split(':').reduce((sum, part) => sum * 60 + Number(part), 0)
const clockOf = (page) => page.textContent('[data-clock]')
const now = () => new Date().getHours() * 60 + new Date().getMinutes()
const near = (one, two) => Math.min((one - two + 1440) % 1440, (two - one + 1440) % 1440) < 4

async function visit(width, more = {}) {
  const context = await browser.newContext({ viewport: { width, height: width === 390 ? 844 : 900 }, ...more })
  const page = await context.newPage()
  await page.goto(base)
  await page.waitForSelector('[data-stage] canvas.shown', { state: 'attached', timeout: 60000 })
  return { context, page }
}
const starts = (page) => page.waitForFunction(() => sessionStorage.getItem('slowlight-day'), null, { timeout: 15000 }).then(() => true, () => false)

for (const width of [1440, 390]) {
  const { context, page } = await visit(width)
  expect(await starts(page), `${width}: the day starts by itself`)
  const seen = new Set()
  const began = Date.now()
  let over = 0
  if (folder) mkdirSync(folder, { recursive: true })
  for (let i = 0; Date.now() - began < 32000; i++) {
    const clock = minutes(await clockOf(page))
    if (!near(clock, now())) {
      seen.add(Math.floor(clock / 60))
      over = Date.now() - began
    }
    if (folder && i % 4 === 0) await page.screenshot({ path: join(folder, `${width}-${String(Date.now() - began).padStart(5, '0')}.jpg`), type: 'jpeg' })
    await page.waitForTimeout(250)
  }
  const { words, slow } = await page.evaluate(() => {
    const button = document.querySelector('[data-day-play]')
    return { words: button.textContent, slow: 'slow' in button.dataset }
  })
  const end = slow ? 'ended early because this computer draws fewer than 12 frames a second' : `then the button says "${words}"`
  expect(seen.size >= (slow ? 4 : 22), `${width}: it showed ${seen.size} different hours in ${(over / 1000).toFixed(1)} s, ${end}`)
  expect(near(minutes(await clockOf(page)), now()), `${width}: it ends at the real hour`)
  await page.reload()
  await page.waitForTimeout(5000)
  expect(near(minutes(await clockOf(page)), now()), `${width}: a reload does not play it again`)
  await context.close()

  for (const [name, target] of [['a wallpaper', '.strip label:has([value=pines])'], ['a palette', '.colours label:nth-child(2)'], ['Pause', '[data-stage] [data-motion]'], ['the picture', '.show-text h1']]) {
    const { context, page } = await visit(width)
    await starts(page)
    await page.waitForTimeout(3000)
    const moving = !near(minutes(await clockOf(page)), now())
    await page.click(target)
    await page.waitForTimeout(400)
    const [one, two] = [await clockOf(page), (await page.waitForTimeout(700), await clockOf(page))]
    expect(moving && near(minutes(one), now()) && near(minutes(two), now()), `${width}: a click on ${name} stops it`)
    await context.close()
  }

  const calm = await visit(width, { reducedMotion: 'reduce' })
  await calm.page.waitForTimeout(6000)
  const played = await calm.page.evaluate(() => sessionStorage.getItem('slowlight-day'))
  expect(!played && near(minutes(await clockOf(calm.page)), now()), `${width}: it never starts with reduced motion`)
  await calm.context.close()
}
await browser.close()
close()
console.log(problems.length ? `${problems.length} problems` : 'the day plays as it should')
process.exit(problems.length ? 1 : 0)
