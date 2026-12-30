/* A moving wallpaper laid over its still picture. Only one of them runs on a page at a time. */
import { createPlayer } from '../../../web/player.js'

const files = import.meta.glob('../generated/*.json', { query: '?url', import: 'default', eager: true })
const loaded = new Map()
export const calm = matchMedia('(prefers-reduced-motion: reduce)')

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

  /* Draws the first frame before it takes the place of the picture, so nothing flashes. */
  async show(id, settings = {}) {
    const turn = ++this.turn
    this.settings = { ...this.settings, ...settings }
    const [wallpaper, shaders] = await Promise.all([load(id), load('shaders')])
    if (turn !== this.turn) return
    const canvas = document.createElement('canvas')
    canvas.setAttribute('aria-hidden', 'true')
    const player = await createPlayer(canvas, wallpaper, shaders, { scale: this.scale, ratio: this.fit(canvas), ...this.settings })
    await player.still()
    if (turn !== this.turn) return player.destroy()
    this.clear()
    this.player = player
    this.canvas = canvas
    this.holder.append(canvas)
    requestAnimationFrame(() => canvas.classList.add('shown'))
    this.watcher = new ResizeObserver(() => player.set({ ratio: this.fit(canvas) }))
    this.watcher.observe(this.holder)
    player.lost.then(() => this.player === player && this.clear())
    if (this.wants) this.start()
  }

  fit(canvas) {
    const ratio = Math.min(devicePixelRatio || 1, this.sharpness)
    const width = Math.max(16, Math.round(this.holder.clientWidth * ratio))
    const height = Math.max(16, Math.round(this.holder.clientHeight * ratio))
    if (canvas.width !== width || canvas.height !== height) Object.assign(canvas, { width, height })
    return ratio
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
