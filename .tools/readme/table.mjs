/*
 * Writes the table of all wallpapers into the README, between its two marks.
 * Usage: node .tools/readme/table.mjs
 */
import { readFileSync, writeFileSync } from 'node:fs'
import { name, order, wallpapers } from '../../site/src/data/wallpapers.js'

const file = new URL('../../README.md', import.meta.url)
const cell = (id) => `[![${name(id)}](docs/readme/${id}.webp)](https://slowlight.dawidolko.pl/wallpapers/${id}/) **${name(id)}** ${wallpapers[id].en.summary}`
const rows = []
for (let i = 0; i < order.length; i += 3) rows.push(`| ${[0, 1, 2].map((k) => (order[i + k] ? cell(order[i + k]) : '')).join(' | ')} |`)
const table = ['<!-- wallpapers -->', '| | | |', '| --- | --- | --- |', ...rows, '<!-- /wallpapers -->'].join('\n')
writeFileSync(file, readFileSync(file, 'utf8').replace(/<!-- wallpapers -->[^]*<!-- \/wallpapers -->/, table))
