/*
 * Opens every page of the built site in a real browser: axe in both colour
 * schemes, no sideways scroll from 320 px, no error in the console. With a
 * folder it also saves pictures of the pages for a person to look at.
 * Usage: CHROME=<path> node tests/audit.browser.mjs [folder] [only,these,paths]
 */
import { mkdirSync, readFileSync } from 'node:fs'
import { createRequire } from 'node:module'
import { join } from 'node:path'
import sharp from 'sharp'
import { dist, launch, serve } from './serve.mjs'

const axe = readFileSync(createRequire(import.meta.url).resolve('axe-core/axe.min.js'), 'utf8')
const [folder, only] = process.argv.slice(2)
const map = readFileSync(join(dist, 'sitemap.xml'), 'utf8')
const all = [...map.matchAll(/<loc>https:\/\/slowlight\.dawidolko\.pl([^<]*)</g)].map(([, path]) => path)
const scenes = all.filter((path) => /^\/wallpapers\/[a-z]+\/$/.test(path)).length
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

/* The two buttons for the size of the text show "A" and are named in words; they belong to the shared panel. */
async function audit(page, name) {
  const wide = await page.evaluate(() => document.documentElement.scrollWidth - innerWidth)
  if (wide > 0) problems.push(`${name}: ${wide} px wider than the screen`)
  if (!(await page.evaluate(() => 'axe' in globalThis))) await page.addScriptTag({ content: axe })
  const found = await page.evaluate(async () => {
    const { violations } = await axe.run({ exclude: '.a11yp__size' }, { runOnly: ['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa', 'wcag22aa', 'best-practice'] })
    return violations.map(({ id, nodes }) => `${id}, ${nodes.length} times, first ${nodes[0].target}`)
  })
  problems.push(...found.map((text) => `${name}: ${text}`))
}

const expect = (truth, text) => truth || problems.push(text)
const small = { viewport: { width: 320, height: 640 }, reducedMotion: 'reduce', bypassCSP: true }

for (const path of paths)
  for (const colorScheme of ['light', 'dark']) {
    const { context, page } = await open({ ...small, colorScheme }, path)
    await audit(page, `${path} ${colorScheme}`)
    await context.close()
  }

/* White text over the lightest wallpapers at noon: the picture behind it must stay dark enough. */
async function behind(page, name) {
  await page.waitForTimeout(1500)
  const boxes = await page.evaluate(() => [...document.querySelectorAll('.show-text :is(h1, p:not(.actions))')].map((one) => {
    const range = document.createRange()
    range.selectNodeContents(one)
    const { x, y, width, height } = range.getBoundingClientRect()
    return { left: Math.ceil(x), top: Math.ceil(y), width: Math.floor(width), height: Math.floor(height) }
  }))
  await page.addStyleTag({ content: '.show-text { visibility: hidden }' })
  const shot = await page.screenshot()
  for (const box of boxes) {
    const pixels = await sharp(shot).extract(box).removeAlpha().raw().toBuffer()
    const light = []
    for (let i = 0; i < pixels.length; i += 3) {
      const [r, g, b] = [0, 1, 2].map((k) => ((pixels[i + k] / 255 + 0.055) / 1.055) ** 2.4)
      light.push(0.2126 * r + 0.7152 * g + 0.0722 * b)
    }
    const contrast = 1.05 / (light.sort((a, b) => a - b)[Math.floor(light.length * 0.99)] + 0.05)
    if (contrast < 4.5) problems.push(`${name}: text at ${box.top} px has a contrast of ${contrast.toFixed(2)}`)
  }
}

if (!only)
  for (const width of [390, 1440, 1920])
    for (const path of ['/?scene=ink&palette=sumi&hour=12', '/?scene=contours&hour=12', '/wallpapers/contours/?hour=12', '/wallpapers/papercut/?palette=paper-white&hour=12', '/?scene=pleat&palette=porcelain&hour=12', '/wallpapers/windowlight/?palette=plaster&hour=12', '/?scene=hearth&hour=12', '/wallpapers/fluted/?palette=smoke&hour=12', '/wallpapers/cloudsea/?hour=12', '/wallpapers/mobile/?palette=monochrome&hour=12', '/wallpapers/raked/?hour=12', '/wallpapers/downtown/?hour=12', '/wallpapers/viaduct/?hour=12', '/wallpapers/lanterns/?hour=12']) {
      const { context, page } = await open({ ...small, viewport: { width, height: 900 } }, path)
      await behind(page, `${path} ${width}`)
      if (folder && width !== 1920) {
        mkdirSync(folder, { recursive: true })
        await page.addStyleTag({ content: '.show-text { visibility: visible !important }' })
        await page.screenshot({ path: join(folder, `light-${path.replaceAll(/[^a-z]+/g, '-')}-${width}.png`) })
      }
      await context.close()
    }

/* A browser without WebGPU gets the same picture from WebGL 2. */
if (!only)
  for (const scene of map.match(/(?<=\.pl\/wallpapers\/)[a-z]+(?=\/<)/g)) {
    const context = await browser.newContext({ viewport: { width: 1440, height: 900 } })
    await context.addInitScript(() => Object.defineProperty(Navigator.prototype, 'gpu', { get: () => undefined }))
    const page = await context.newPage()
    page.on('pageerror', (error) => problems.push(`WebGL ${scene}: ${error.message}`))
    page.on('console', (message) => message.type() === 'error' && problems.push(`WebGL ${scene}: ${message.text().slice(0, 200)}`))
    await page.goto(`${base}/wallpapers/${scene}/`)
    const drawn = await page.waitForSelector('[data-stage] canvas.shown', { state: 'attached', timeout: 30000 }).then(() => true, () => false)
    expect(drawn && !(await page.evaluate(() => navigator.gpu)), `WebGL ${scene}: no picture`)
    await page.waitForTimeout(1000)
    if (folder) await page.locator('[data-stage]').screenshot({ path: join(folder, `webgl-${scene}.png`) })
    await context.close()
  }

/* What a visitor does: choose, open the window with the command, filter, keep, go to the neighbour. */
if (!only) {
  if (folder) mkdirSync(folder, { recursive: true })
  const picture = (page, name) => folder && page.screenshot({ path: join(folder, `${name}.png`) })
  for (const width of [390, 1440]) {
    const size = { ...small, viewport: { width, height: 844 } }
    const { context, page } = await open(size, '/')
    if (width === 390) {
      await page.click('.menu-button')
      expect(await page.isVisible('#menu'), 'the menu does not open')
      await picture(page, 'menu-390')
      await page.keyboard.press('Escape')
    }
    if (width === 1440) {
      await page.click('.support-button')
      expect(await page.isVisible('#support .ways'), 'the support does not open')
      await audit(page, 'support')
      await picture(page, 'support-1440')
      await page.keyboard.press('Escape')
    }
    await page.click('.a11yp__toggle')
    await audit(page, `panel ${width}`)
    await picture(page, `panel-${width}`)
    await page.keyboard.press('Escape')
    await page.evaluate(() => dispatchEvent(Object.assign(new Event('beforeinstallprompt'), { prompt() {}, userChoice: Promise.resolve() })))
    expect(await page.isVisible('[data-pwa-install]'), 'the footer has no install button')
    await page.click('.strip label:has([value=tideline])')
    await page.waitForFunction(() => document.querySelectorAll('[name=palette]')[1]?.value === 'baltic')
    await page.click('.colours label:has([value=baltic])')
    await page.click('[data-use]')
    expect(/ Tideline /.test(await page.textContent('#use-name')), 'the window does not name the wallpaper')
    const command = await page.textContent('[data-command]')
    expect(command.includes('set tideline --palette baltic'), `the command is ${command}`)
    expect(page.url().endsWith('?scene=tideline&palette=baltic'), `the address is ${page.url()}`)
    await audit(page, `use ${width}`)
    await picture(page, `use-${width}`)
    await page.keyboard.press('Escape')
    await page.reload()
    expect(await page.isChecked('[value=tideline]'), 'a reload forgets the scene')

    await page.goto(`${base}/wallpapers/?colour=green&light=night`)
    const names = () => page.locator('[data-scene-card]:visible').count()
    const green = await names()
    expect(green > 2 && green < scenes, `${green} green wallpapers`)
    await page.locator('[data-keep]:visible').first().click()
    await page.click('.chip:has([name=favourites])')
    expect((await names()) === 1, 'the favourite is not kept')
    await audit(page, `filters ${width}`)
    await picture(page, `filters-${width}`)
    await page.locator('[data-scene-card]:visible a').click()
    await page.waitForURL(/palette=.*hour=/)
    const before = page.url()
    await page.keyboard.press('ArrowRight')
    await page.waitForURL((url) => url.href !== before)
    await context.close()
  }
}

if (folder) {
  mkdirSync(folder, { recursive: true })
  const pictures = only ? paths : ['/', '/?hour=18.7', '/pl/', '/wallpapers/', '/wallpapers/rain/', '/install/', '/how-it-stays-light/', '/write-your-own/', '/faq/', '/compare/', '/settings/', '/accessibility/']
  for (const path of pictures)
    for (const [width, colorScheme] of [[1440, 'light'], [1440, 'dark'], [1920, 'light'], [768, 'light'], [390, 'light'], [390, 'dark']]) {
      const { context, page } = await open({ colorScheme, viewport: { width, height: width === 390 ? 844 : width === 768 ? 1024 : 900 } }, path)
      const name = join(folder, `${path === '/?hour=18.7' ? 'evening' : path.replaceAll('/', ' ').trim().replaceAll(' ', '-') || 'home'}-${width}${colorScheme === 'dark' ? '-dark' : ''}`)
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
