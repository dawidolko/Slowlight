/*
 * The one inline script of the site. It runs while the page is still being read,
 * chooses the still that is nearest to the hour of the visitor and puts the same
 * hour into the controls, so that the first paint already shows the right light.
 * The policy of the page allows exactly this text by its SHA-256.
 */
import { createHash } from 'node:crypto'

function early() {
  const wish = new URLSearchParams(location.search)
  const asked = wish.get('hour')
  const now = new Date()
  const hour = asked && asked >= 0 && asked < 24 ? Number(asked) : now.getHours() + now.getMinutes() / 60
  const scene = document.querySelector('[data-hours]')
  const image = scene?.querySelector('img[data-first]')
  if (image) {
    const { id, ids, palettes, hours, sky } = JSON.parse(scene.dataset.hours)
    const shown = ids.includes(wish.get('scene')) ? wish.get('scene') : id
    const palette = palettes.indexOf(wish.get('palette'))
    const shape = scene.clientWidth < scene.clientHeight ? 'tall' : 'wide'
    const away = (other) => Math.min(Math.abs(other - hour), 24 - Math.abs(other - hour))
    const nearest = hours.reduce((best, other, i) => (away(other) < away(hours[best]) ? i : best), 0)
    const own = shown === id && palette < 1
    if (own) scene.style.background = `linear-gradient(${sky[shape][nearest].match(/.{6}/g).map((colour) => `#${colour}`)})`
    scene.dataset.shape = shape
    image.removeAttribute('data-first')
    image.src =
      shown === id && palette > 0
        ? `/stills/${id}-${palettes[palette]}-animated-wallpaper-1280w.webp`
        : `/stills/hours/${shown}-at-${String(hours[nearest]).replace('.', '-')}-${shape}.webp`
  }
  const panel = document.querySelector('[data-panel]')
  if (panel) {
    panel.querySelector('[data-hour]').value = hour
    panel.querySelector('[data-clock]').textContent = [hour, (hour % 1) * 60].map((part) => String(Math.floor(part)).padStart(2, '0')).join(':')
    panel.hidden = false
  }
  const agent = navigator.userAgent
  const system = /Android|iPhone|iPad/.test(agent) ? '' : /Windows/.test(agent) ? 'windows' : /Linux/.test(agent) ? 'linux' : /Mac/.test(agent) ? 'macos' : ''
  document.querySelectorAll('[data-get]').forEach((link) => {
    if (!system) return
    const files = { macos: 'macos-universal.tar.gz', windows: 'windows-x64.zip', linux: 'linux-x64.tar.gz' }
    link.textContent = link.dataset.get.replace('{system}', { macos: 'macOS', windows: 'Windows', linux: 'Linux' }[system])
    link.href = `https://github.com/dawidolko/Slowlight/releases/latest/download/slowlight-${files[system]}`
  })
}

export const script = `(${early})()`
export const allowed = `'sha256-${createHash('sha256').update(script).digest('base64')}'`
