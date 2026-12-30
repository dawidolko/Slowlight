/* The clock and the colours of the website have to agree with the desktop engine. */
import assert from 'node:assert/strict'
import { readFileSync, readdirSync } from 'node:fs'
import { test } from 'node:test'
import { earthRotation, readHeader, sun, tones } from '../web/clock.js'

const data = process.env.WEB_DATA ?? 'site/src/generated'
const read = (name) => JSON.parse(readFileSync(`${data}/${name}.json`, 'utf8'))
const close = (a, b, what) => assert.ok(Math.abs(a - b) < 2e-5, `${what}: ${a} against ${b}`)

test('sun and tones equal those of the engine', () => {
  const { palette, rows } = read('clock')
  for (const row of rows) {
    const light = sun(row.hour, 6.5, 20)
    for (const key of ['x', 'elevation', 'day', 'dusk', 'night']) close(light[key], row[key], `${key} at ${row.hour}`)
    tones(palette, light).forEach((tone, i) => tone.forEach((c, k) => close(c, row.tones[i][k], `tone ${i} at ${row.hour}`)))
  }
})

test('the sky turns by the same angle', () => {
  const { earth } = read('clock')
  close(earthRotation(new Date(earth.unix * 1000)), earth.angle, 'angle')
})

test('the header reader of the editor reads every wallpaper', () => {
  for (const file of readdirSync('wallpapers')) {
    const wallpaper = read(file.replace('.wgsl', ''))
    const header = readHeader(readFileSync(`wallpapers/${file}`, 'utf8'))
    assert.equal(header.title, wallpaper.title)
    assert.deepEqual(header.palettes.map(({ id, day }) => ({ id, day })), wallpaper.palettes.map(({ id, day }) => ({ id, day })))
  }
})
