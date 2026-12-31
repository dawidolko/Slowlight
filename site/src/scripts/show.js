/*
 * The large live wallpaper and its controls. What a visitor chooses is kept in
 * the address, so that it can be shared and survives a reload.
 */
import { hourOf, sun, tones } from '../../../web/clock.js'
import { Live, calm, load } from './live.js'

const DAY = 24000
const stage = document.querySelector('[data-stage]')
const panel = document.querySelector('[data-panel]')
const words = JSON.parse(panel.dataset.words)
const names = JSON.parse(panel.dataset.names)
const home = 'home' in stage.dataset
const part = (name, from = panel) => from.querySelector(`[data-${name}]`)
const range = part('hour')
const hold = part('motion', stage)
const dayButton = part('day-play')
const live = new Live(part('scene', stage))
const wish = new URLSearchParams(location.search)
const number = (text) => (text !== null && text !== '' && text >= 0 && text < 24 ? Number(text) : null)

const state = {
  id: home && Object.hasOwn(names, wish.get('scene')) ? wish.get('scene') : stage.dataset.wallpaper,
  palettes: [],
  palette: 0,
  hour: number(wish.get('hour')),
  paused: calm.matches,
  seen: true,
  broken: false,
}

const clockText = (hour) => [hour, (hour % 1) * 60].map((value) => String(Math.floor(value + 1e-6)).padStart(2, '0')).join(':')
const css = (tone) => `rgb(${tone.map((c) => Math.round(255 * (c <= 0.0031308 ? 12.92 * c : 1.055 * Math.min(c, 1) ** (1 / 2.4) - 0.055))).join()})`

function follow() {
  if (state.paused || !state.seen || state.broken) live.stop()
  else live.start()
  hold.lastElementChild.textContent = state.paused ? words.play : words.pause
  hold.toggleAttribute('data-held', state.paused)
  hold.hidden = state.broken
}

function showHour(hour) {
  range.value = hour
  range.setAttribute('aria-valuetext', clockText(hour))
  part('clock').textContent = clockText(hour)
}

const present = () => state.hour ?? hourOf(new Date())

/* The slider lies on the colours that the palette has through the day. */
function paintDay() {
  panel.querySelectorAll('[data-day] g').forEach((column, i, all) => {
    const colours = tones(state.palettes[state.palette], sun(((i + 0.5) * 24) / all.length))
    ;[...column.children].forEach((block, k) => block.setAttribute('fill', css(colours[k])))
  })
}

/* The buttons of the palettes are cloned from the first one, which the page brings along. */
function listColours() {
  const box = part('colours')
  const sample = box.firstElementChild
  const made = state.palettes.map(({ id, title, dusk }, i) => {
    const label = sample.cloneNode(true)
    const input = label.querySelector('input')
    input.value = id
    input.checked = i === state.palette
    ;[dusk[2], dusk[3], dusk[0]].forEach((colour, k) => label.querySelectorAll('path')[k].setAttribute('fill', colour))
    label.querySelector('span').lastChild.textContent = title
    return label
  })
  box.replaceChildren(...made)
}

function remember() {
  const query = new URLSearchParams()
  if (home && state.id !== stage.dataset.wallpaper) query.set('scene', state.id)
  if (state.palette) query.set('palette', state.palettes[state.palette].id)
  if (state.hour !== null) query.set('hour', String(Math.round(state.hour * 100) / 100))
  const text = query.size ? `?${query}` : ''
  history.replaceState(null, '', location.pathname + text + location.hash)
  tellOthers()
}

/* The links and the window with the command follow the choice. */
function tellOthers() {
  const palette = state.palettes[state.palette]
  const open = part('open')
  if (open) {
    const query = new URLSearchParams(state.palette ? { palette: palette.id } : {})
    if (state.hour !== null) query.set('hour', String(Math.round(state.hour * 100) / 100))
    open.href = `${panel.dataset.root}wallpapers/${state.id}/${query.size ? `?${query}` : ''}`
  }
  panel.querySelectorAll('[data-size]').forEach((link) => (link.href = `/stills/${state.id}-${palette.id}-animated-wallpaper-${link.dataset.size}.jpg`))
  document.dispatchEvent(new CustomEvent('chosen', { detail: { id: state.id, name: names[state.id], palette: palette.id } }))
}

async function change(palette = 0) {
  const { id } = state
  const { palettes } = await load(id)
  if (id !== state.id) return
  state.palettes = palettes
  state.palette = Math.max(0, typeof palette === 'string' ? palettes.findIndex((one) => one.id === palette) : palette)
  listColours()
  paintDay()
  tellOthers()
  if (state.broken) return
  await live.show(id, { palette: state.palette, hour: state.hour }).catch(() => {
    state.broken = true
    follow()
  })
}

/* A day in 24 seconds. It ends early when the graphics card cannot keep up for two seconds. */
const day = {
  timer: 0,
  slow: 0,
  start() {
    if (state.broken) return
    this.stop()
    const from = present()
    const begun = performance.now()
    if (state.paused) {
      state.paused = false
      follow()
    }
    dayButton.textContent = words.stop
    delete dayButton.dataset.slow
    this.slow = 0
    this.timer = setInterval(() => {
      const gone = performance.now() - begun
      const { fps = 24 } = live.player?.stats ?? {}
      this.slow = gone > 3000 && fps < 12 ? this.slow || gone : 0
      const behind = this.slow > 0 && gone - this.slow > 2000
      if (behind) dayButton.dataset.slow = ''
      if (gone >= DAY || !state.seen || document.hidden || state.paused || behind) return this.stop()
      const hour = (from + (gone / DAY) * 24) % 24
      showHour(hour)
      live.set({ hour })
    }, 1000 / 24)
  },
  stop() {
    if (!this.timer) return
    clearInterval(this.timer)
    this.timer = 0
    dayButton.textContent = words.day
    showHour(present())
    live.set({ hour: state.hour })
  },
}

panel.addEventListener('input', ({ target }) => {
  if (target === range) {
    day.stop()
    state.hour = Number(range.value) % 24
    showHour(state.hour)
    live.set({ hour: state.hour })
  }
  if (target.name === 'palette') {
    state.palette = state.palettes.findIndex(({ id }) => id === target.value)
    live.set({ palette: state.palette })
    paintDay()
  }
  if (target.name === 'scene') {
    state.id = target.value
    change()
  }
})
panel.addEventListener('change', remember)

part('now').addEventListener('click', () => {
  day.stop()
  state.hour = null
  showHour(present())
  live.set({ hour: null })
  remember()
})
dayButton.addEventListener('click', () => (day.timer ? day.stop() : day.start()))
hold.addEventListener('click', () => {
  state.paused = !state.paused
  if (state.paused) day.stop()
  follow()
})

const share = part('share')
share?.addEventListener('click', async () => {
  await navigator.clipboard.writeText(location.href)
  share.textContent = words.copied
  setTimeout(() => (share.textContent = words.share), 2000)
})

/* On the page of a wallpaper the arrows go to its neighbours, unless a control uses them. */
if (!home)
  document.addEventListener('keydown', (event) => {
    if (event.altKey || event.ctrlKey || event.metaKey || event.target.closest('input, select, textarea, pre, dialog')) return
    const side = { ArrowLeft: 'left', ArrowRight: 'right' }[event.key]
    if (side) stage.querySelector(`[data-side=${side}]`).click()
  })

document.addEventListener('live:calm', () => {
  day.stop()
  state.paused = true
  follow()
})
document.addEventListener('live:free', follow)
new IntersectionObserver(
  ([entry]) => {
    state.seen = entry.isIntersecting
    follow()
  },
  { threshold: 0.05 },
).observe(stage)

setInterval(() => {
  if (state.hour === null && !day.timer && !document.hidden) showHour(present())
}, 10000)

if (home) panel.querySelector(`[name=scene][value="${state.id}"]`).checked = true
showHour(present())
await change(wish.get('palette') ?? 0)

/* The day plays once in a visit, so that the page explains its slider by itself. */
if (home && !calm.matches && state.hour === null && !sessionStorage.getItem('slowlight-day')) {
  let touched = false
  const touch = ({ target }) => {
    touched = true
    if (target !== dayButton) day.stop()
  }
  document.addEventListener('pointerdown', touch)
  document.addEventListener('keydown', touch)
  setTimeout(() => {
    if (touched || state.paused || !state.seen || document.hidden) return
    sessionStorage.setItem('slowlight-day', 'played')
    day.start()
  }, 2500)
}
