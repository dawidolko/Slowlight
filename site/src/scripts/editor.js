/* The small live editor: the header and the shader are read exactly as the desktop program reads them. */
import { readHeader } from '../../../web/clock.js'
import { createPlayer } from '../../../web/player.js'
import { calm, load } from './live.js'

const box = document.querySelector('[data-editor]')
const code = box.querySelector('textarea')
const says = box.querySelector('[role=status]')
const holder = box.querySelector('[data-scene]')
const hour = box.querySelector('[name=hour]')
const motion = box.querySelector('[data-motion]')
const first = code.value
let player = null
let moving = !calm.matches

function follow() {
  if (moving) player?.start()
  else player?.stop()
  motion.textContent = moving ? motion.dataset.pause : motion.dataset.play
}

async function run() {
  try {
    const { palettes, ...header } = readHeader(code.value)
    const canvas = document.createElement('canvas')
    const ratio = Math.min(devicePixelRatio || 1, 1.5)
    Object.assign(canvas, { width: Math.round(holder.clientWidth * ratio), height: Math.round(holder.clientHeight * ratio) })
    canvas.setAttribute('aria-hidden', 'true')
    const wallpaper = { ...header, source: code.value, palettes }
    const next = await createPlayer(canvas, wallpaper, await load('shaders'), { ratio, scale: 1, hour: Number(hour.value) })
    await next.still()
    player?.destroy()
    player = next
    holder.replaceChildren(canvas)
    canvas.classList.add('shown')
    follow()
    code.removeAttribute('aria-invalid')
    says.textContent = box.dataset.plain
    setTimeout(() => {
      if (player === next && next.stats.gpu) says.textContent = box.dataset.ok.replace('{ms}', next.stats.gpu.toFixed(2))
    }, 1500)
  } catch (problem) {
    code.setAttribute('aria-invalid', 'true')
    says.textContent = problem.message
  }
}

if (navigator.gpu && (await navigator.gpu.requestAdapter())) {
  box.querySelector('[data-run]').addEventListener('click', run)
  box.querySelector('[data-reset]').addEventListener('click', () => {
    code.value = first
    run()
  })
  motion.addEventListener('click', () => {
    moving = !moving
    follow()
  })
  document.addEventListener('live:calm', () => {
    moving = false
    follow()
  })
  hour.addEventListener('input', () => player?.set({ hour: Number(hour.value) }))
  code.addEventListener('keydown', (event) => {
    if (event.key === 'Enter' && (event.ctrlKey || event.metaKey)) run()
  })
  new IntersectionObserver(([entry]) => (entry.isIntersecting ? follow() : player?.stop())).observe(holder)
  document.addEventListener('visibilitychange', () => (document.hidden ? player?.stop() : follow()))
  run()
} else says.textContent = box.dataset.needs
