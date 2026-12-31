/* sitemap.xml with both languages of every page. */
import { picture, scenes, site } from '../data/site.js'
import { guides, languages, root } from '../data/ui.js'

export function GET() {
  const pages = ['', 'wallpapers/', ...scenes.map(({ id }) => `wallpapers/${id}/`), ...guides.map((guide) => `${guide}/`)]
  const urls = pages.flatMap((path) =>
    languages.map((lang) => {
      const scene = scenes.find(({ id }) => path === `wallpapers/${id}/`)
      const other = languages.map((code) => `<xhtml:link rel="alternate" hreflang="${code}" href="${site}${root(code)}${path}"/>`)
      other.push(`<xhtml:link rel="alternate" hreflang="x-default" href="${site}/${path}"/>`)
      const images = (scene?.palettes ?? []).map(({ id }) => `<image:image><image:loc>${site}${picture(scene.id, id, '1280w')}</image:loc></image:image>`)
      return `<url><loc>${site}${root(lang)}${path}</loc>${other.join('')}${images.join('')}</url>`
    }),
  )
  const spaces = 'xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" xmlns:xhtml="http://www.w3.org/1999/xhtml" xmlns:image="http://www.google.com/schemas/sitemap-image/1.1"'
  return new Response(`<?xml version="1.0" encoding="UTF-8"?>\n<urlset ${spaces}>\n${urls.join('\n')}\n</urlset>\n`)
}
