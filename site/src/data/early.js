/*
 * The two inline scripts of the site, which run while the page is still being
 * read. "colours" sets the light or the dark theme before the first paint and
 * drives the switch in the header: the system decides until the visitor does.
 * "early" chooses the still that is nearest to the hour of the visitor and puts
 * the same hour into the controls, so that the first paint already shows the
 * right light. The policy of the page allows exactly these texts by SHA-256.
 */
import { createHash } from 'node:crypto'

function colours() {
  const key = 'slowlight-theme'
  const system = matchMedia('(prefers-color-scheme: dark)')
  let chosen = null
  const show = () => {
    const theme = ['light', 'dark'].includes(chosen) ? chosen : system.matches ? 'dark' : 'light'
    document.documentElement.dataset.theme = theme
    document.querySelector('meta[name=color-scheme]').content = theme
    document.querySelectorAll('meta[name=theme-color]').forEach((meta) => (meta.content = theme === 'dark' ? '#151316' : '#ffffff'))
    document.querySelector('[data-theme-switch]')?.setAttribute('aria-pressed', theme === 'dark')
  }
  const read = () => {
    try {
      chosen = localStorage.getItem(key) ?? chosen
    } catch {}
    show()
  }
  read()
  system.addEventListener('change', show)
  addEventListener('DOMContentLoaded', show)
  addEventListener('pageshow', ({ persisted }) => persisted && read())
  addEventListener('storage', (event) => event.key === key && read())
  addEventListener('click', ({ target }) => {
    if (!target.closest?.('[data-theme-switch]')) return
    chosen = document.documentElement.dataset.theme === 'dark' ? 'light' : 'dark'
    try {
      localStorage.setItem(key, chosen)
    } catch {}
    show()
  })
}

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

export const theme = `(${colours})()`
export const script = `(${early})()`
export const allowed = [theme, script].map((text) => `'sha256-${createHash('sha256').update(text).digest('base64')}'`).join(' ')
