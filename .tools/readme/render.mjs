/*
 * Makes the pictures of the README and the sharing picture of the website with
 * the real program: banner, time-lapse and gallery; and the icons of the site.
 * Usage: node .tools/readme/render.mjs <path to slowlight> [icons,banner,gallery,day]
 * Needs site/node_modules, and CHROME (the path of a browser) for the banner.
 */
import { execFileSync } from 'node:child_process'
import { mkdirSync, mkdtempSync, readFileSync, rmSync } from 'node:fs'
import { createRequire } from 'node:module'
import { tmpdir } from 'node:os'
import { join, resolve } from 'node:path'

const root = resolve(import.meta.dirname, '../..')
const need = createRequire(join(root, 'site/package.json'))
const sharp = need('sharp')
const { chromium } = need(process.env.PLAYWRIGHT ?? 'playwright-core')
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

const mark = readFileSync(join(root, 'site/public/favicon.svg'), 'utf8').replace(/<style>.*?<\/style>/, '')
const parts = process.argv[3]?.split(',') ?? ['icons', 'banner', 'gallery', 'day']
const wants = (part) => parts.includes(part)

/* The icons of the installed website: the white mark on violet. A maskable icon keeps its middle 80 per cent. */
if (wants('icons'))
  for (const [name, size, share, radius] of [
    ['icon-192', 192, 0.68, 0.2],
    ['icon-512', 512, 0.68, 0.2],
    ['icon-maskable-512', 512, 0.54, 0],
    ['apple-touch-icon', 180, 0.64, 0],
  ]) {
    const edge = (size * (1 - share)) / 2
    const inner = mark.replace('<svg ', `<svg x="${edge}" y="${edge}" width="${size * share}" height="${size * share}" fill="#fff" `)
    const picture = `<svg xmlns="http://www.w3.org/2000/svg" width="${size}" height="${size}"><rect width="100%" height="100%" rx="${size * radius}" fill="#a800d1"/>${inner}</svg>`
    await sharp(Buffer.from(picture)).png({ palette: true }).toFile(join(root, `site/public/${name}.png`))
  }

/* The banner: one scene on one screen, cut into four hours of the same day. */
if (wants('banner')) {
  const browser = await chromium.launch({ executablePath: process.env.CHROME })
  const page = await browser.newPage()
  const fonts = `@font-face { font-family: F; src: url(${inline(font, 'font/woff2')}); font-weight: 400 700 }`
  const hours = [6.4, 12.5, 19.7, 23].map((hour) => inline(still('dunes', '1600x900', hour, 900, join(work, `hour-${hour}.png`)), 'image/png'))
  await page.setViewportSize({ width: 1600, height: 560 })
  await page.setContent(`<style>
    ${fonts}
    body { margin: 0; width: 1600px; height: 560px; box-sizing: border-box; border-bottom: 12px solid #a800d1; background: #f4f2f5; color: #17141a; font-family: F; position: relative }
    main { position: absolute; left: 68px; top: 78px; width: 620px }
    .name { display: flex; align-items: center; gap: 14px; font-size: 40px; font-weight: 700; letter-spacing: -0.02em }
    .name svg { width: 48px; fill: #a800d1 }
    h1 { margin: 30px 0 0; font-size: 62px; line-height: 1.04; letter-spacing: -0.025em; font-weight: 700 }
    p { margin: 26px 0 0; font-size: 25px; line-height: 1.4; color: #5d5862 }
    .screen { position: absolute; right: 68px; top: 52px; width: 720px; height: 405px; border: 12px solid #17141a; border-radius: 12px; background: #17141a; display: flex; gap: 3px; overflow: hidden }
    .screen i { flex: 1; background-size: 720px 405px }
    .foot { position: absolute; right: 398px; top: 481px; width: 84px; height: 34px; background: #17141a }
    .base { position: absolute; right: 318px; top: 511px; width: 244px; height: 10px; border-radius: 5px 5px 0 0; background: #17141a }
    ${hours.map((picture, i) => `i:nth-child(${i + 1}) { background-image: url(${picture}); background-position: ${-i * 180.75}px 0 }`).join('')}
  </style><main><div class="name">${mark}Slowlight</div><h1>Wallpapers that follow the light of your day</h1>
  <p>Animated and drawn by the graphics card, for Windows, macOS and Linux.</p></main>
  <div class="screen"><i></i><i></i><i></i><i></i></div><div class="foot"></div><div class="base"></div>`)
  await page.evaluate(() => document.fonts.load('700 20px F').then(() => document.fonts.ready))
  await sharp(await page.screenshot()).webp({ quality: 90 }).toFile(join(out, 'banner.webp'))

  const card = still('dunes', '2400x1260', 19.7, 900, join(work, 'card.png'))
  await page.setViewportSize({ width: 1200, height: 630 })
  await page.setContent(`<style>
    ${fonts}
    body { margin: 0; width: 1200px; height: 630px; background: url(${inline(card, 'image/png')}) center / cover; font-family: F; color: #fff }
    main { position: absolute; left: 6%; top: 11% }
    h1 { margin: 0; font-size: 104px; line-height: 1; letter-spacing: -0.03em; font-weight: 700 }
    p { margin: 14px 0 0; font-size: 30px; font-weight: 500 }
  </style><main><h1>Slowlight</h1><p>Light animated wallpapers for Windows, macOS and Linux</p></main>`)
  await page.evaluate(() => document.fonts.load('700 20px F').then(() => document.fonts.ready))
  await page.screenshot({ path: join(root, 'site/public/og/slowlight-animated-wallpapers.jpg'), type: 'jpeg', quality: 88 })
  await browser.close()
}

if (wants('gallery')) for (const [id, { hour }] of Object.entries(wallpapers)) {
  const file = still(id, '1600x900', hour, 900, join(work, `${id}.png`))
  await sharp(file).resize(640).webp({ quality: 82 }).toFile(join(out, `${id}.webp`))
}

/* A day in four seconds for each scene: the light and the motion are real, only the clock is fast. */
if (wants('day')) {
  const frames = ['dunes', 'papercut', 'aurora', 'tideline'].flatMap((id) =>
    Array.from({ length: 32 }, (_, i) => still(id, '768x432', 5 + i * 0.6, 600 + i * 1.5, join(work, `${id}-${i}.png`))),
  )
  await sharp(frames, { join: { animated: true } })
    .webp({ quality: 62, effort: 5, loop: 0, delay: frames.map(() => 125) })
    .toFile(join(out, 'a-day-in-four-seconds.webp'))
}
rmSync(work, { recursive: true })
