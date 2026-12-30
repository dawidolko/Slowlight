/* A picture of the gallery moves while the pointer or the keyboard is on it. */
import { Live, calm } from './live.js'

const WAIT = 180

document.querySelectorAll('[data-scene-card]').forEach((card) => {
  const holder = card.querySelector('[data-scene]')
  const image = holder.querySelector('img')
  let live = null
  let palette = 0
  let timer = 0

  const begin = () => {
    if (calm.matches || live) return
    clearTimeout(timer)
    timer = setTimeout(() => {
      live = new Live(holder, { sharpness: 1 })
      live.onInterrupt = end
      live.start()
      live.show(card.dataset.sceneCard, { palette, hour: Number(card.dataset.hour) }).catch(() => {})
    }, WAIT)
  }
  const end = () => {
    clearTimeout(timer)
    live?.dispose()
    live = null
  }

  card.addEventListener('pointerenter', (event) => event.pointerType === 'mouse' && begin())
  card.addEventListener('pointerleave', () => !card.matches(':focus-within') && end())
  card.addEventListener('focusin', () => card.matches(':has(:focus-visible)') && begin())
  card.addEventListener('focusout', (event) => !card.contains(event.relatedTarget) && end())
  card.addEventListener('change', ({ target }) => {
    palette = Number(target.value)
    image.srcset = target.dataset.srcset
    live?.set({ palette })
  })
})
