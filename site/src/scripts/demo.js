/* The demonstration: a window slides over a small desktop, and the frames stop. */
import { Live, calm } from './live.js'

const desk = document.querySelector('[data-desk]')
const button = document.querySelector('[data-cover]')
const says = document.querySelector('[data-says]')
const words = JSON.parse(says.dataset.words)
const live = new Live(desk.querySelector('[data-scene]'), { sharpness: 1.5 })
let covered = false
let seen = false
let asked = !calm.matches
let shown = false

function follow() {
  if (seen && asked && !covered) live.start()
  else live.stop()
}

button.hidden = false
button.dataset.off = button.textContent
button.addEventListener('click', () => {
  asked = true
  covered = !covered
  desk.toggleAttribute('data-covered', covered)
  button.textContent = covered ? button.dataset.on : button.dataset.off
  follow()
})
new IntersectionObserver(
  ([entry]) => {
    seen = entry.isIntersecting
    if (seen && !shown) {
      shown = true
      live.show(desk.dataset.id, { hour: Number(desk.dataset.hour) }).catch(() => (says.textContent = words.none))
    }
    follow()
  },
  { threshold: 0.4 },
).observe(desk)

document.addEventListener('live:calm', () => {
  asked = false
  follow()
})

let before = 0
setInterval(() => {
  const frames = live.player?.stats.frames
  if (frames === undefined || !seen) return
  const count = Math.max(0, frames - before)
  before = frames
  says.textContent = covered ? words.covered : live.player.running ? words.drawing.replace('{count}', count) : words.still
}, 1000)
