/*
 * Films the first seconds of a page in a real browser, new and reloaded, and
 * fails when the large wallpaper jumps in brightness or when anything moves.
 * Usage: CHROME=<path> node tests/flicker.browser.mjs [folder for the frames]
 */
import { mkdirSync } from 'node:fs'
import { join } from 'node:path'
import sharp from 'sharp'
import { launch, serve } from './serve.mjs'

const JUMP = 0.04
const SHIFT = 0.01
const keep = process.argv[2]
const { base, close } = await serve()
const browser = await launch()

/* The page believes that it is this hour, does not play its day, and collects every layout shift. */
const prepare = (hour) => {
  const Real = Date
  const now = new Real()
  const move = new Real(now.getFullYear(), now.getMonth(), now.getDate(), Math.floor(hour), (hour % 1) * 60).getTime() - now.getTime()
  globalThis.Date = class extends Real {
    constructor(...given) {
      super(...(given.length ? given : [Real.now() + move]))
    }
    static now = () => Real.now() + move
  }
  sessionStorage.setItem('slowlight-day', 'played')
  globalThis.shifts = 0
  new PerformanceObserver((list) => list.getEntries().forEach((entry) => (globalThis.shifts += entry.value))).observe({ type: 'layout-shift', buffered: true })
}

async function film(page, go) {
  const session = await page.context().newCDPSession(page)
  const frames = []
  session.on('Page.screencastFrame', ({ data, metadata, sessionId }) => {
    frames.push({ at: metadata.timestamp * 1000, data: Buffer.from(data, 'base64') })
    session.send('Page.screencastFrameAck', { sessionId }).catch(() => {})
  })
  await session.send('Page.startScreencast', { format: 'png', everyNthFrame: 1 })
  await go()
  await page.waitForSelector('[data-scene] canvas.shown', { state: 'attached', timeout: 60000 }).catch(() => console.log('  the scene never started'))
  await page.waitForTimeout(1200)
  await session.send('Page.stopScreencast')
  await session.detach()
  return frames
}

async function brightness(frames, box, width) {
  const values = []
  for (const { at, data } of frames) {
    const { width: real, height: tall } = await sharp(data).metadata()
    const k = real / width
    const [left, top] = [Math.ceil(box.x * k), Math.ceil(box.y * k)]
    const area = { left, top, width: Math.min(real - left, Math.floor(box.width * k)), height: Math.min(tall - top, Math.floor(box.height * k)) }
    const { channels } = await sharp(await sharp(data).removeAlpha().extract(area).png().toBuffer()).stats()
    values.push({ at, light: channels.reduce((sum, { mean }) => sum + mean, 0) / 765 })
  }
  return values
}

let failed = 0
for (const path of ['/', '/wallpapers/rain/'])
  for (const [width, height] of [[1440, 900], [390, 844]])
    for (const hour of [13, 19.4, 23]) {
      const context = await browser.newContext({ viewport: { width, height } })
      await context.addInitScript(prepare, hour)
      const page = await context.newPage()
      for (const kind of ['new', 'reload']) {
        const frames = await film(page, () => (kind === 'new' ? page.goto(base + path) : page.reload()))
        const box = await page.locator('[data-stage] [data-scene]').boundingBox()
        let values = await brightness(frames, { ...box, y: Math.max(0, box.y), height: Math.min(box.height, height - box.y) }, width)
        if (kind === 'new') values = values.slice(values.findIndex(({ light }) => light < 0.98))
        const jumps = values.slice(1).map(({ light }, i) => Math.abs(light - values[i].light))
        const jump = Math.max(0, ...jumps)
        const shift = await page.evaluate(() => globalThis.shifts)
        const bad = jump > JUMP || shift > SHIFT || values.length < 3
        failed += bad
        console.log(`${bad ? 'FAIL' : 'ok  '} ${path} ${width} ${hour} ${kind}: ${values.length} frames, jump ${(jump * 100).toFixed(1)}%, shift ${shift.toFixed(4)}`)
        if (keep) {
          const folder = join(keep, `${path.replaceAll('/', '') || 'home'}-${width}-${hour}-${kind}`)
          mkdirSync(folder, { recursive: true })
          for (const [i, { at, data }] of frames.entries())
            await sharp(data).resize(480).webp({ quality: 70 }).toFile(join(folder, `${String(i).padStart(3, '0')}-${Math.round(at - frames[0].at)}ms.webp`))
        }
      }
      await context.close()
    }
await browser.close()
close()
console.log(failed ? `${failed} problems` : 'steady')
process.exit(failed ? 1 : 0)
