/*
 * Writes the table of all wallpapers and the table of measurements into the
 * README, each between its two marks. With a file, it first takes the output
 * of `slowlight measure` from it into site/src/data/measured.json.
 * Usage: node .tools/readme/table.mjs [<file> <date> <machine> <version>]
 */
import { readFileSync, writeFileSync } from 'node:fs'
import { name, order, wallpapers } from '../../site/src/data/wallpapers.js'

const readme = new URL('../../README.md', import.meta.url)
const numbers = new URL('../../site/src/data/measured.json', import.meta.url)
const [output, date, machine, version] = process.argv.slice(2)

if (output) {
  const found = readFileSync(output, 'utf8').matchAll(/^([a-z]+) +(\d+) +([\d.]+) +([\d.]+) +([\d.]+)$/gm)
  const run = new Map([...found].map(([, id, ...values]) => [id, values.map(Number)]))
  const rows = order.map((id) => [id, ...run.get(id)])
  const result = JSON.stringify([{ date, machine, size: '2560 × 1440', seconds: 10, version, rows }], null, 1)
  writeFileSync(numbers, `${result.replace(/\[\s+("[a-z]+"),\s+([\d.]+),\s+([\d.]+),\s+([\d.]+),\s+([\d.]+)\s+\]/g, '[$1, $2, $3, $4, $5]')}\n`)
}

const cell = (id) => `[![${name(id)}](docs/readme/${id}.webp)](https://slowlight.dawidolko.pl/wallpapers/${id}/) **${name(id)}** ${wallpapers[id].en.summary}`
const gallery = []
for (let i = 0; i < order.length; i += 3) gallery.push(`| ${[0, 1, 2].map((k) => (order[i + k] ? cell(order[i + k]) : '')).join(' | ')} |`)
const [{ rows }] = JSON.parse(readFileSync(numbers, 'utf8'))
const measured = rows.map(([id, fps, scale, gpu, cpu]) => `| ${name(id)} | ${fps} | ${Math.round(scale * 100)}% | ${gpu.toFixed(2)} ms | ${cpu.toFixed(2)} ms |`)

const text = readFileSync(readme, 'utf8')
  .replace(/<!-- wallpapers -->[^]*<!-- \/wallpapers -->/, ['<!-- wallpapers -->', '| | | |', '| --- | --- | --- |', ...gallery, '<!-- /wallpapers -->'].join('\n'))
  .replace(/(\| --- \| ---: \| ---: \| ---: \| ---: \|\n)(\|.*\n)+/, (_, head) => `${head}${measured.join('\n')}\n`)
writeFileSync(readme, text)
