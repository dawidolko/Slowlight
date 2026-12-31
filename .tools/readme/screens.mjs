/*
 * Turns pictures of the browser test into the screenshots of the README.
 * Usage: node .tools/readme/screens.mjs <folder>, where the folder is the
 * artifact "look" of a Website run on GitHub (gh run download <id> -n look).
 */
import { createRequire } from 'node:module'
import { join, resolve } from 'node:path'

const root = resolve(import.meta.dirname, '../..')
const sharp = createRequire(join(root, 'site/package.json'))('sharp')
const shots = {
  'home-1440': 'home-desktop-light',
  'home-1440-dark': 'home-desktop-dark',
  'wallpapers-1440': 'gallery-desktop-light',
  'wallpapers-rain-1440-dark': 'scene-desktop-dark',
  'home-390': 'home-mobile-light',
  'home-390-dark': 'home-mobile-dark',
}
for (const [from, to] of Object.entries(shots))
  await sharp(join(process.argv[2], `${from}.png`)).webp({ quality: 86 }).toFile(join(root, `docs/readme/${to}.webp`))
