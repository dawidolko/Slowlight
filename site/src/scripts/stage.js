/* The large live wallpaper: its drawn desktop, the controls under it and the read-out. */
import { hourOf, sun, tones } from '../../../web/clock.js'
import { Live, calm, load } from './live.js'

const stage = document.querySelector('[data-stage]')
const panel = document.querySelector('[data-panel]')
const words = JSON.parse(panel.dataset.words)
const live = new Live(stage.querySelector('[data-scene]'))
const part = (name) => panel.querySelector(`[data-${name}]`)
const range = part('hour')
const button = part('motion')
const says = part('readout')
const state = { id: stage.dataset.wallpaper, palette: 0, hour: null, covered: false, paused: calm.matches, seen: true, broken: false }
const number = new Intl.NumberFormat(document.documentElement.lang, { maximumFractionDigits: 1, minimumFractionDigits: 1 })

const clockText = (hour) => `${String(Math.floor(hour)).padStart(2, '0')}:${String(Math.floor((hour % 1) * 60)).padStart(2, '0')}`

function follow() {
  if (state.paused || state.covered || !state.seen || state.broken) live.stop()
  else live.start()
  button.textContent = state.paused ? words.play : words.pause
  tell()
}

function tell() {
  const stats = live.player?.stats
  let text = words.starting
  if (state.broken) text = words.none
  else if (state.covered) text = words.covered
  else if (state.paused) text = calm.matches && !state.touched ? words.still : words.paused
  else if (stats?.frames > 12) {
    text = words.running
      .replace('{fps}', number.format(stats.fps))
      .replace('{cpu}', number.format(stats.cpu))
      .replace('{gpu}', stats.gpu ? words.gpu.replace('{ms}', number.format(stats.gpu)) : '')
      .replace('{backend}', stats.backend)
  }
  if (says.textContent !== text) says.textContent = text
}

function showHour() {
  const hour = state.hour ?? hourOf(new Date())
  range.value = hour
  range.setAttribute('aria-valuetext', clockText(hour))
  part('clock').textContent = clockText(hour)
  stage.querySelectorAll('[data-time]').forEach((place) => (place.textContent = clockText(hour)))
}

/* The slider lies on the colours that the palette has through the day. */
async function paintDay() {
  const { palettes } = await load(state.id)
  const css = (tone) => `rgb(${tone.map((c) => Math.round(255 * (c <= 0.0031308 ? 12.92 * c : 1.055 * Math.min(c, 1) ** (1 / 2.4) - 0.055))).join()})`
  panel.querySelectorAll('[data-day] g').forEach((column, i, all) => {
    const colours = tones(palettes[state.palette], sun(((i + 0.5) * 24) / all.length))
    ;[...column.children].forEach((block, k) => block.setAttribute('fill', css(colours[k])))
  })
}

function change() {
  paintDay()
  if (state.broken) return
  live.show(state.id, { palette: state.palette, hour: state.hour }).then(tell, () => {
    state.broken = true
    follow()
  })
}

panel.addEventListener('input', ({ target }) => {
  if (target === range) {
    state.hour = Number(range.value) % 24
    showHour()
    live.set({ hour: state.hour })
  }
  if (target.name.startsWith('palette')) {
    state.palette = Number(target.value)
    if (live.player) live.set({ palette: state.palette })
    paintDay()
  }
  if (target.name === 'system') stage.dataset.system = target.value
  if (target.name === 'wallpaper') {
    state.id = target.value
    state.palette = 0
    panel.querySelectorAll('[data-palettes]').forEach((set) => {
      set.hidden = set.dataset.palettes !== state.id
      if (!set.hidden) set.querySelector('input').checked = true
    })
    change()
  }
})

part('now').addEventListener('click', () => {
  state.hour = null
  showHour()
  live.set({ hour: null })
})

button.addEventListener('click', () => {
  state.paused = !state.paused
  state.touched = true
  follow()
})

document.addEventListener('live:free', follow)

const size = stage.querySelector('[data-maximise]')
size?.addEventListener('click', () => {
  state.covered = stage.toggleAttribute('data-covered')
  size.setAttribute('aria-pressed', state.covered)
  size.setAttribute('aria-label', state.covered ? words.restore : words.maximise)
  size.title = size.getAttribute('aria-label')
  follow()
})

if (stage.dataset.system) {
  const agent = navigator.userAgent
  const system = /Windows/.test(agent) ? 'windows' : /Linux|Android/.test(agent) ? 'linux' : 'macos'
  stage.dataset.system = system
  panel.querySelector(`[name=system][value=${system}]`).checked = true
}

new IntersectionObserver(
  ([entry]) => {
    state.seen = entry.isIntersecting
    follow()
  },
  { threshold: 0.05 },
).observe(stage)

setInterval(() => {
  if (!live.player?.running) return
  tell()
  if (state.hour === null) showHour()
}, 1000)

panel.hidden = false
showHour()
change()
