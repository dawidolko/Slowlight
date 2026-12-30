/*
 * Makes the pictures of the README and the sharing picture of the website with
 * the real program: banner, time-lapse and gallery.
 * Usage: node .tools/readme/render.mjs <path to slowlight>
 * Needs site/node_modules, and CHROME with PLAYWRIGHT (paths of a browser and of playwright-core).
 */
import { execFileSync } from 'node:child_process'
import { mkdirSync, mkdtempSync, readFileSync, rmSync } from 'node:fs'
import { createRequire } from 'node:module'
import { tmpdir } from 'node:os'
import { join, resolve } from 'node:path'

const root = resolve(import.meta.dirname, '../..')
const need = createRequire(join(root, 'site/package.json'))
const sharp = need('sharp')
const { chromium } = need(process.env.PLAYWRIGHT)
const { wallpapers } = await import(join(root, 'site/src/data/wallpapers.js'))
const program = resolve(process.argv[2])
const work = mkdtempSync(join(tmpdir(), 'slowlight-'))
const out = join(root, 'docs/readme')
mkdirSync(out, { recursive: true })
mkdirSync(join(root, 'site/public/og'), { recursive: true })

const still = (id, size, hour, seconds, file, palette) => {
  const more = palette ? ['--palette', palette] : []
  const run = ['still', id, '--size', size, '--hour', String(hour), '--seconds', String(seconds), '--out', file, ...more]
  execFileSync(program, run, { stdio: 'ignore', env: { ...process.env, SLOWLIGHT_HOME: work } })
  return file
}
const inline = (file, type) => `data:${type};base64,${readFileSync(file).toString('base64')}`
const font = join(root, 'site/node_modules/@fontsource-variable/familjen-grotesk/files/familjen-grotesk-latin-wght-normal.woff2')

async function title(page, picture, [width, height], size, file) {
  await page.setViewportSize({ width, height })
  await page.setContent(`<style>
    @font-face { font-family: F; src: url(${inline(font, 'font/woff2')}); font-weight: 400 700 }
    body { margin: 0; width: ${width}px; height: ${height}px; background: url(${inline(picture, 'image/png')}) center / cover; font-family: F; color: #fff }
    main { position: absolute; left: 6%; top: 11% }
    h1 { margin: 0; font-size: ${size}px; line-height: 1; letter-spacing: -0.03em; font-weight: 700 }
    p { margin: ${size * 0.14}px 0 0; font-size: ${size * 0.29}px; font-weight: 500 }
  </style><main><h1>Slowlight</h1><p>Light animated wallpapers for Windows, macOS and Linux</p></main>`)
  await page.evaluate(() => document.fonts.load('700 20px F').then(() => document.fonts.ready))
  await page.screenshot({ path: file, type: 'jpeg', quality: 88 })
}

const browser = await chromium.launch({ executablePath: process.env.CHROME })
const page = await browser.newPage()
const wide = still('dunes', '2560x1040', 19.7, 900, join(work, 'banner.png'))
await title(page, wide, [1600, 650], 112, join(out, 'banner.jpg'))
const card = still('dunes', '2400x1260', 19.7, 900, join(work, 'card.png'))
await title(page, card, [1200, 630], 104, join(root, 'site/public/og/slowlight-animated-wallpapers.jpg'))
await browser.close()

for (const [id, { hour }] of Object.entries(wallpapers)) {
  const file = still(id, '1600x900', hour, 900, join(work, `${id}.png`))
  await sharp(file).resize(640).webp({ quality: 82 }).toFile(join(out, `${id}.webp`))
}

/* A day in four seconds for each scene: the light and the motion are real, only the clock is fast. */
const frames = ['dunes', 'papercut', 'aurora', 'tideline'].flatMap((id) =>
  Array.from({ length: 32 }, (_, i) => still(id, '768x432', 5 + i * 0.6, 600 + i * 1.5, join(work, `${id}-${i}.png`))),
)
await sharp(frames, { join: { animated: true } })
  .webp({ quality: 62, effort: 5, loop: 0, delay: frames.map(() => 125) })
  .toFile(join(out, 'a-day-in-four-seconds.webp'))
rmSync(work, { recursive: true })
