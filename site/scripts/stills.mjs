/*
 * Renders every picture of the website with the real program.
 * Usage: node scripts/stills.mjs <path to slowlight> [--quick]
 */
import { execFile, execFileSync } from 'node:child_process'
import { existsSync, mkdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs'
import { join, resolve } from 'node:path'
import { promisify } from 'node:util'
import sharp from 'sharp'
import { hourPicture, hours, sizes } from '../src/data/hours.js'
import { wallpapers } from '../src/data/wallpapers.js'

const [program, flag] = process.argv.slice(2)
const quick = flag === '--quick'
const out = resolve('public/stills')
const index = JSON.parse(readFileSync('src/generated/index.json', 'utf8'))
mkdirSync(out, { recursive: true })

const render = (id, palette, size, hour, file) => {
  if (existsSync(file)) return
  const run = ['still', id, '--palette', palette, '--size', size, '--hour', String(hour), '--seconds', '900', '--out', file]
  execFileSync(resolve(program), run, { stdio: ['ignore', 'ignore', 'inherit'], env: { ...process.env, SLOWLIGHT_HOME: '/tmp/slowlight-stills' } })
}

for (const { id, palettes } of index) {
  const { hour, night } = wallpapers[id]
  for (const [i, palette] of palettes.entries()) {
    const views = i === 0 ? [['', hour], ['-night', night]] : [['', hour]]
    for (const [mark, at] of views) {
      const name = `${out}/${id}-${palette.id}${mark}-animated-wallpaper`
      if (existsSync(`${name}-1280w.webp`)) continue
      const source = `${out}/source.png`
      rmSync(source, { force: true })
      render(id, palette.id, '2560x1440', at, source)
      const widths = i === 0 ? [640, 1280, 2560] : [640, 1280]
      for (const width of widths) {
        await sharp(source).resize(width).webp({ quality: width > 2000 ? 80 : 84, effort: 5 }).toFile(`${name}-${width}w.webp`)
      }
      rmSync(source)
    }
    if (quick) continue
    for (const size of ['2560x1440', '3840x2160', '1290x2796'])
      render(id, palette.id, size, hour, `${out}/${id}-${palette.id}-animated-wallpaper-${size}.jpg`)
  }
  render(id, palettes[0].id, '1200x630', hour, `${out}/${id}-${palettes[0].id}-animated-wallpaper-1200x630.jpg`)
  console.log(id)
}

/* One small still for each hour, and five colours of it from top to bottom, which fill its place while it loads. */
const start = promisify(execFile)
const skies = {}
const jobs = index.flatMap(({ id, palettes }) => {
  skies[id] = { wide: [], tall: [] }
  return Object.entries(sizes).flatMap(([shape, size]) =>
    hours.map((hour, i) => async () => {
      const file = join('public', hourPicture(id, hour, shape))
      if (!existsSync(file)) {
        const source = `${file}.png`
        const run = ['still', id, '--palette', palettes[0].id, '--size', size.join('x'), '--hour', String(hour), '--seconds', '900', '--out', source]
        await start(resolve(program), run, { env: { ...process.env, SLOWLIGHT_HOME: '/tmp/slowlight-stills' } })
        await sharp(source).webp({ quality: 80, effort: 5 }).toFile(file)
        rmSync(source)
      }
      const rows = await sharp(file).removeAlpha().resize(1, 5, { fit: 'fill', kernel: 'linear' }).raw().toBuffer()
      skies[id][shape][i] = rows.toString('hex').match(/.{6}/g).join('')
    }),
  )
})
mkdirSync(`${out}/hours`, { recursive: true })
await Promise.all(Array.from({ length: 3 }, async () => {
  for (let job = jobs.shift(); job; job = jobs.shift()) await job()
}))
writeFileSync('src/generated/skies.json', JSON.stringify(skies))
console.log('hours')
