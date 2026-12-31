/* Reads the built pages and checks what search engines and readers depend on. */
import assert from 'node:assert/strict'
import { createHash } from 'node:crypto'
import { existsSync, readFileSync, readdirSync } from 'node:fs'
import { join } from 'node:path'
import { test } from 'node:test'
import { ui } from '../src/data/ui.js'
import { wallpapers } from '../src/data/wallpapers.js'
import { homeFor } from '../src/scripts/language.js'

const dist = new URL('../dist/', import.meta.url).pathname
const files = readdirSync(dist, { recursive: true }).filter((file) => file.endsWith('.html') && !file.startsWith('google'))
const pages = files.map((file) => ({ file, html: readFileSync(join(dist, file), 'utf8') }))
const open = pages.filter(({ html }) => !html.includes('content="noindex"'))
const plain = (text) => text.replaceAll('&#39;', "'").replaceAll('&amp;', '&').replaceAll('&quot;', '"')
const one = (html, pattern) => plain(html.match(pattern)?.[1] ?? '')

test('every page has a unique title and description of the right length', () => {
  const seen = new Set()
  for (const { file, html } of open) {
    const title = one(html, /<title>([^<]*)/)
    const description = one(html, /name="description" content="([^"]*)/)
    assert.ok(title.length > 15 && title.length <= 60, `${file}: title has ${title.length} characters`)
    assert.ok(description.length >= 100 && description.length <= 155, `${file}: description has ${description.length}`)
    for (const text of [title, description]) {
      assert.ok(!seen.has(text), `${file}: "${text}" is used twice`)
      seen.add(text)
    }
  }
})

test('one h1, a canonical address and three alternates', () => {
  for (const { file, html } of open) {
    assert.equal(html.match(/<h1/g)?.length, 1, `${file}: h1`)
    assert.equal(html.match(/rel="canonical"/g)?.length, 1, `${file}: canonical`)
    assert.equal(html.match(/hreflang="(en|pl|x-default)" href="https/g)?.length, 3, `${file}: alternates`)
  }
})

test('English is the default and Polish is only a choice', () => {
  const page = (file) => pages.find((one) => one.file === file).html
  const home = page('index.html')
  assert.match(home, /<html lang="en">/)
  assert.match(home, /class="language" href="\/pl\/" hreflang="pl"/)
  assert.match(page('pl/index.html'), /<html lang="pl">/)
  assert.match(page('pl/index.html'), /class="language" href="\/" hreflang="en"/)
  for (const { file, html } of open) {
    const path = file.replace(/index\.html$/, '').replace(/^pl\//, '')
    const [address, lang, locale] = file.startsWith('pl/') ? [`/pl/${path}`, 'pl', 'pl_PL'] : [`/${path}`, 'en', 'en_GB']
    const site = 'https://slowlight.dawidolko.pl'
    assert.ok(html.includes(`<html lang="${lang}">`), `${file}: lang`)
    assert.ok(html.includes(`rel="canonical" href="${site}${address}"`), `${file}: canonical`)
    assert.ok(html.includes(`hreflang="x-default" href="${site}/${path}"`), `${file}: x-default`)
    assert.ok(html.includes(`og:url" content="${site}${address}"`), `${file}: og:url`)
    assert.ok(html.includes(`og:locale" content="${locale}"`), `${file}: og:locale`)
  }
  const map = readFileSync(join(dist, 'sitemap.xml'), 'utf8')
  assert.equal(map.match(/hreflang="x-default"/g).length, map.match(/<loc>/g).length)
  assert.ok(!/hreflang="x-default" href="[^"]*\/pl\//.test(map))
  assert.equal(homeFor('/', null), null)
  assert.equal(homeFor('/', 'en'), null)
  assert.equal(homeFor('/', 'pl'), '/pl/')
  assert.equal(homeFor('/faq/', 'pl'), null)
  const scripts = readdirSync(join(dist, '_astro')).filter((file) => file.endsWith('.js'))
  for (const file of scripts)
    assert.ok(!/navigator\.languages?/.test(readFileSync(join(dist, '_astro', file), 'utf8')), `${file} asks for the language of the browser`)
})

test('every internal link and picture exists', () => {
  const missing = new Set()
  for (const { file, html } of pages)
    for (const [, address] of html.matchAll(/(?:href|src)="(\/[^"#?]*)/g)) {
      const target = join(dist, address.endsWith('/') ? `${address}index.html` : address)
      if (!existsSync(target) && !(process.env.QUICK && /-\d+x\d+\.jpg$/.test(address))) missing.add(`${file} -> ${address}`)
    }
  assert.deepEqual([...missing], [])
})

test('nothing inline that the policy would block', () => {
  for (const { file, html } of pages) {
    assert.ok(!/ style="/.test(html), `${file}: style attribute`)
    assert.ok(!/<style/.test(html), `${file}: style element`)
    for (const [, tag, text] of html.matchAll(/<script([^>]*)>([^]*?)<\/script>/g)) {
      const hash = `'sha256-${createHash('sha256').update(text).digest('base64')}'`
      assert.ok(/ src=|application\/ld\+json/.test(tag) || html.includes(hash), `${file}: ${tag}`)
    }
  }
})

test('structured data parses, and texts have no em dash', () => {
  for (const { file, html } of pages) {
    for (const [, text] of html.matchAll(/ld\+json">(.*?)<\/script>/g)) JSON.parse(text)
    assert.ok(!html.includes('—'), `${file}: em dash`)
  }
})

test('both languages have the same texts', () => {
  const keys = (value, path = '') => (value && typeof value === 'object' ? Object.entries(value).flatMap(([key, one]) => keys(one, `${path}.${key}`)) : [path])
  assert.deepEqual(keys(ui.pl), keys(ui.en))
})

test('every wallpaper can be found with the filters', () => {
  const index = JSON.parse(readFileSync(new URL('../src/generated/index.json', import.meta.url), 'utf8'))
  for (const { id, palettes } of index) {
    const { moods, colours } = wallpapers[id]
    assert.ok(moods.length && moods.every((mood) => mood in ui.en.filter.moods), `${id}: moods`)
    assert.deepEqual(Object.keys(colours).sort(), palettes.map((palette) => palette.id).sort(), `${id}: colours`)
    assert.ok(Object.values(colours).every((colour) => colour in ui.en.filter.colours), `${id}: unknown colour`)
  }
})

test('the site can be installed, with a manifest for each language', () => {
  for (const { file, html } of open) {
    const manifest = file.startsWith('pl/') ? '/manifest-pl.webmanifest' : '/manifest.webmanifest'
    assert.ok(html.includes(`rel="manifest" href="${manifest}"`), `${file}: manifest`)
    for (const part of ['/a11y/a11y-panel.js', '/support/support-button.js', '/pwa.js']) assert.ok(html.includes(`src="${part}"`), `${file}: ${part}`)
    for (const place of ['https://github.com/sponsors/dawidolko', 'https://buycoffee.to/dawidolko', 'data-pwa-install']) assert.ok(html.includes(place), `${file}: ${place}`)
  }
  for (const name of ['manifest', 'manifest-pl']) {
    const { icons, start_url } = JSON.parse(readFileSync(join(dist, `${name}.webmanifest`), 'utf8'))
    for (const { src } of icons) assert.ok(existsSync(join(dist, src)), src)
    assert.ok(existsSync(join(dist, start_url, 'index.html')))
  }
  const worker = readFileSync(join(dist, 'sw.js'), 'utf8')
  assert.ok(!worker.includes('__PWA_'), 'the version is not stamped')
  for (const path of worker.match(/\/_astro\/[^' ]+/g)) assert.ok(existsSync(join(dist, path)), `sw.js: ${path}`)
  for (const [, path] of worker.matchAll(/^ {2}'(\/[^']+)',$/gm)) assert.ok(existsSync(join(dist, path)), `sw.js: ${path}`)
})
