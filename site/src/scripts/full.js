/* The /live/ page: one wallpaper over the whole window, for Plash and similar programs. */
import { calm, Live, load } from './live.js'

const wish = new URLSearchParams(location.search)
const index = await load('index')
const wallpaper = index.find(({ id }) => id === wish.get('wallpaper')) ?? index[0]
const palette = Math.max(0, wallpaper.palettes.findIndex(({ id }) => id === wish.get('palette')))
const live = new Live(document.querySelector('[data-scene]'), { sharpness: 2 })
if (!calm.matches) live.start()
live.show(wallpaper.id, { palette })
