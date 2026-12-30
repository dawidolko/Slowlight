/*
 * The one inline script of the site. It runs while the page is still being read,
 * chooses the still that is nearest to the hour of the visitor and puts the same
 * hour into the controls, so that the first paint already shows the right light.
 * The policy of the page allows exactly this text by its SHA-256.
 */
import { createHash } from 'node:crypto'

function early() {
  const asked = new URLSearchParams(location.search).get('hour')
  const now = new Date()
  const hour = asked !== null && asked >= 0 && asked < 24 ? Number(asked) : now.getHours() + now.getMinutes() / 60
  const scene = document.querySelector('[data-hours]')
  const image = scene?.querySelector('img[data-first]')
  if (image) {
    const { id, hours, sky } = JSON.parse(scene.dataset.hours)
    const shape = scene.clientWidth < scene.clientHeight ? 'tall' : 'wide'
    const away = (other) => Math.min(Math.abs(other - hour), 24 - Math.abs(other - hour))
    const nearest = hours.reduce((best, other, i) => (away(other) < away(hours[best]) ? i : best), 0)
    const colours = sky?.[shape]?.[nearest]
    if (colours) scene.style.background = `linear-gradient(${colours.match(/.{6}/g).map((colour) => `#${colour}`)})`
    scene.dataset.shape = shape
    image.removeAttribute('data-first')
    image.src = `/stills/hours/${id}-at-${String(hours[nearest]).replace('.', '-')}-${shape}.webp`
  }
  const panel = document.querySelector('[data-panel]')
  if (panel) {
    const text = [hour, (hour % 1) * 60].map((part) => String(Math.floor(part)).padStart(2, '0')).join(':')
    panel.querySelector('[data-hour]').value = hour
    panel.querySelector('[data-clock]').textContent = text
    document.querySelectorAll('[data-time]').forEach((place) => (place.textContent = text))
    panel.hidden = false
  }
}

export const script = `(${early})()`
export const allowed = `'sha256-${createHash('sha256').update(script).digest('base64')}'`
