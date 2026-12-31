/*
 * Writes what the window shows about each wallpaper from the texts of the
 * website, so that both say the same: crates/window/scenes.json, and the icons
 * from the favicon. `--check` only says whether the file is up to date.
 * Usage: node .tools/window/data.mjs [--check]
 */
import { readFileSync, writeFileSync } from 'node:fs'
import { createRequire } from 'node:module'
import { order, wallpapers } from '../../site/src/data/wallpapers.js'

const file = new URL('../../crates/window/scenes.json', import.meta.url)
const scenes = order.map((id) => ({ id, moods: wallpapers[id].moods, hour: wallpapers[id].hour, pl: wallpapers[id].pl.summary }))
const text = `[\n${scenes.map((scene) => ` ${JSON.stringify(scene)}`).join(',\n')}\n]\n`

if (process.argv.includes('--check')) {
  if (readFileSync(file, 'utf8') !== text) throw new Error('crates/window/scenes.json is old: node .tools/window/data.mjs')
} else {
  writeFileSync(file, text)
  const sharp = createRequire(new URL('../../site/package.json', import.meta.url))('sharp')
  const mark = readFileSync(new URL('../../site/public/favicon.svg', import.meta.url), 'utf8').replace(/<style>.*<\/style>/, '')
  const draw = (name, fill, size) =>
    sharp(Buffer.from(mark.replace('<circle', `<g fill="${fill}"><circle`).replace('</svg>', '</g></svg>')), { density: 300 })
      .resize(size, size)
      .png({ compressionLevel: 9 })
      .toFile(new URL(`../../crates/window/icons/${name}.png`, import.meta.url).pathname)
  await Promise.all([draw('mark', '#c44ae6', 64), draw('mark-template', '#000', 44)])
}
