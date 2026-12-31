/* Addresses, still pictures and structured data that several pages share. */
import index from '../generated/index.json'
import { order, name, wallpapers } from './wallpapers.js'
import { tieAll } from './text.js'
import { root } from './ui.js'

export const site = 'https://slowlight.dawidolko.pl'
export const scenes = order.map((id) => ({ ...index.find((entry) => entry.id === id), name: name(id), ...wallpapers[id], pl: tieAll(wallpapers[id].pl) }))
export const downloads = ['2560x1440', '3840x2160', '1290x2796']
export const version = '0.4.0'

export const scenePath = (lang, id) => `${root(lang)}wallpapers/${id}/`
export const picture = (id, palette, size, night = false) =>
  `/stills/${id}-${palette}${night ? '-night' : ''}-animated-wallpaper-${size}.${size.endsWith('w') ? 'webp' : 'jpg'}`
export const srcset = (id, palette, night) =>
  [640, 1280].map((width) => `${picture(id, palette, `${width}w`, night)} ${width}w`).join(', ')

export const breadcrumbs = (items) => ({
  '@context': 'https://schema.org',
  '@type': 'BreadcrumbList',
  itemListElement: items.map(([label, path], i) => ({
    '@type': 'ListItem',
    position: i + 1,
    name: label,
    item: site + path,
  })),
})
