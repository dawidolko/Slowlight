/* A picture of the gallery moves while the pointer or the keyboard is on it. */
import { Live, calm } from './live.js'

const WAIT = 180

document.querySelectorAll('[data-scene-card]').forEach((card) => {
  const holder = card.querySelector('[data-scene]')
  let live = null
  let timer = 0

  const begin = () => {
    if (calm.matches || live) return
    clearTimeout(timer)
    timer = setTimeout(() => {
      live = new Live(holder, { sharpness: 1 })
      live.onInterrupt = end
      live.start()
      live.show(card.dataset.sceneCard, { palette: Number(card.dataset.palette ?? 0), hour: Number(card.dataset[card.dataset.light ?? 'hour']) }).catch(() => {})
    }, WAIT)
  }
  const end = () => {
    clearTimeout(timer)
    live?.dispose()
    live = null
  }

  document.addEventListener('live:calm', end)
  card.addEventListener('pointerenter', (event) => event.pointerType === 'mouse' && begin())
  card.addEventListener('pointerleave', () => !card.matches(':focus-within') && end())
  card.addEventListener('focusin', () => card.matches(':has(:focus-visible)') && begin())
  card.addEventListener('focusout', (event) => !card.contains(event.relatedTarget) && end())
})
