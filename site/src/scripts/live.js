/* A moving wallpaper laid over its still picture. Only one of them runs on a page at a time. */
import { createPlayer } from '../../../web/player.js'
import { shapes } from '../data/hours.js'

const files = import.meta.glob('../generated/*.json', { query: '?url', import: 'default', eager: true })
const loaded = new Map()

/* No motion by itself when the system asks for it, or the accessibility panel does ("Stop animations"). */
const system = matchMedia('(prefers-reduced-motion: reduce)')
const panel = () => document.documentElement.classList.contains('a11yp-motion')
export const calm = {
  get matches() {
    return system.matches || panel()
  },
}
let still = panel()
new MutationObserver(() => {
  if (panel() === still) return
  still = !still
  if (still) document.dispatchEvent(new Event('live:calm'))
}).observe(document.documentElement, { attributes: true, attributeFilter: ['class'] })

/* The second of the animation that every still of the site shows. */
const STILL = 900
const FADE = 400
const nextFrame = () => new Promise((resolve) => requestAnimationFrame(resolve))

export function load(name) {
  if (!loaded.has(name)) loaded.set(name, fetch(files[`../generated/${name}.json`]).then((answer) => answer.json()))
  return loaded.get(name)
}

let running = null

export class Live {
  constructor(holder, { sharpness = 1.5, scale = 0.75 } = {}) {
    this.holder = holder
    this.sharpness = sharpness
    this.scale = scale
    this.player = null
    this.turn = 0
    this.wants = false
    this.settings = {}
  }

  /*
   * The canvas starts at the same second of the animation and with the same
   * framing as the still under it. It stays invisible until its first frame has
   * been drawn and shown to the compositor, and then fades in over the still.
   */
  async show(id, settings = {}) {
    const turn = ++this.turn
    this.settings = { ...this.settings, ...settings }
    const [wallpaper, shaders] = await Promise.all([load(id), load('shaders')])
    if (turn !== this.turn) return
    const canvas = document.createElement('canvas')
    canvas.setAttribute('aria-hidden', 'true')
    const player = await createPlayer(canvas, wallpaper, shaders, { scale: this.scale, origin: STILL, ...this.fit(canvas), ...this.settings })
    const drop = () => (player.destroy(), canvas.remove())
    if (turn !== this.turn) return drop()
    this.holder.append(canvas)
    player.set(this.settings)
    await player.still()
    await nextFrame()
    await nextFrame()
    if (turn !== this.turn) return drop()
    const before = [this.player, this.canvas]
    this.watcher?.disconnect()
    this.player = player
    this.canvas = canvas
    canvas.classList.add('shown')
    before[0]?.stop()
    setTimeout(() => (before[0]?.destroy(), before[1]?.remove()), FADE + 50)
    this.watcher = new ResizeObserver(() => {
      const [width, height] = [canvas.width, canvas.height]
      const fit = this.fit(canvas)
      player.set(fit)
      if (player.running && (canvas.width !== width || canvas.height !== height)) player.redraw()
    })
    this.watcher.observe(this.holder)
    player.lost.then(() => this.player === player && this.clear())
    if (this.wants) this.start()
  }

  /* The canvas has the shape of the still and covers the holder like it; only the part in view is drawn. */
  fit(canvas) {
    const ratio = Math.min(devicePixelRatio || 1, this.sharpness)
    const [across, down] = [Math.max(16, this.holder.clientWidth), Math.max(16, this.holder.clientHeight)]
    const shape = shapes[this.holder.dataset.shape] ?? across / down
    const whole = [Math.max(across, down * shape), Math.max(down, across / shape)]
    const [width, height] = whole.map((side) => Math.round(side * ratio))
    if (canvas.width !== width || canvas.height !== height) Object.assign(canvas, { width, height })
    return { ratio, crop: [across / whole[0], down / whole[1]] }
  }

  set(settings) {
    this.settings = { ...this.settings, ...settings }
    this.player?.set(settings)
  }

  start() {
    this.wants = true
    const before = running
    running = this
    if (before && before !== this) before.interrupt()
    if (!document.hidden) this.player?.start()
  }

  stop() {
    this.wants = false
    this.player?.stop()
    if (running !== this) return
    running = null
    document.dispatchEvent(new Event('live:free'))
  }

  interrupt() {
    this.stop()
    this.onInterrupt?.()
  }

  clear() {
    this.watcher?.disconnect()
    this.player?.destroy()
    this.canvas?.remove()
    this.player = this.canvas = null
  }

  dispose() {
    this.turn += 1
    this.stop()
    this.clear()
  }
}

document.addEventListener('visibilitychange', () => {
  if (!running?.player) return
  if (document.hidden) running.player.stop()
  else running.player.start()
})
