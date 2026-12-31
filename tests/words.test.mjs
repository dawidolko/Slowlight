/* The collection grows with the folder: no text counts it by hand, and the README shows every wallpaper. */
import assert from 'node:assert/strict'
import { readFileSync, readdirSync } from 'node:fs'
import { test } from 'node:test'

const root = new URL('../', import.meta.url)
const read = (path) => readFileSync(new URL(path, root), 'utf8')
const guides = ['en', 'pl'].flatMap((lang) => readdirSync(new URL(`site/src/content/${lang}/`, root)).map((file) => `site/src/content/${lang}/${file}`))
const number = String.raw`(\d+|ten|eleven|twelve|fifteen|twenty|dziesięć|jedenaście|dwanaście|piętnaście|dwadzieścia)`
const counted = new RegExp(String.raw`(?<![\p{L}\d.])${number}([ -]\p{L}+){0,2} (wallpapers|scenes|tapet|tapety|scen|sceny)(?!\p{L})`, 'giu')

test('no text counts the wallpapers by hand', () => {
  for (const path of ['README.md', 'site/src/data/ui.js', 'site/src/data/faq.js', ...guides])
    assert.deepEqual(read(path).match(counted) ?? [], [], path)
})

test('the README shows every wallpaper', () => {
  const text = read('README.md')
  for (const file of readdirSync(new URL('wallpapers/', root))) assert.ok(text.includes(`/wallpapers/${file.replace('.wgsl', '')}/`), file)
})

test('every wallpaper has two hours, moods, colours for its palettes and texts in both languages', async () => {
  const { wallpapers } = await import('../site/src/data/wallpapers.js')
  for (const file of readdirSync(new URL('wallpapers/', root))) {
    const id = file.replace('.wgsl', '')
    const scene = wallpapers[id]
    assert.ok(scene, id)
    for (const hour of [scene.hour, scene.night]) assert.ok(hour >= 0 && hour < 24, `${id}: hour ${hour}`)
    assert.ok(scene.moods.length > 0, id)
    const palettes = [...read(`wallpapers/${file}`).matchAll(/^id = "([^"]+)"/gm)].map(([, name]) => name)
    assert.deepEqual(Object.keys(scene.colours).sort(), palettes.sort(), id)
    for (const lang of ['en', 'pl']) {
      const { title, description } = scene[lang]
      assert.ok(title.length <= 60 && description.length >= 100 && description.length <= 155, `${id} ${lang}`)
    }
  }
})
