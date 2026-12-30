/* Draws a still of any size on the visitor's graphics card and saves it. */
import { createPlayer } from '../../../web/player.js'
import { load } from './live.js'

const form = document.querySelector('[data-render]')

form.hidden = false
form.addEventListener('submit', async (event) => {
  event.preventDefault()
  const values = new FormData(form)
  const [width, height, hour, palette] = ['width', 'height', 'hour', 'palette'].map((name) => Number(values.get(name)))
  const id = form.dataset.render
  const says = form.querySelector('[role=status]')
  says.textContent = form.dataset.rendering
  try {
    const [wallpaper, shaders] = await Promise.all([load(id), load('shaders')])
    const canvas = Object.assign(document.createElement('canvas'), { width, height })
    const ratio = Math.max(0.5, Math.min(width, height) / 900)
    const player = await createPlayer(canvas, wallpaper, shaders, { palette, hour, scale: 1, ratio, seconds: 900 })
    const drawn = player.still()
    const file = await new Promise((resolve) => canvas.toBlob(resolve, 'image/png'))
    await drawn
    if (!file) throw new Error('no picture')
    const link = Object.assign(document.createElement('a'), {
      href: URL.createObjectURL(file),
      download: `slowlight-${id}-${wallpaper.palettes[palette].id}-${width}x${height}.png`,
    })
    link.click()
    setTimeout(() => URL.revokeObjectURL(link.href), 60000)
    player.destroy()
    says.textContent = form.dataset.rendered
  } catch {
    says.textContent = form.dataset.failed
  }
})
