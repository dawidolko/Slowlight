/* llms.txt: the site in plain text for language models. */
import { getCollection } from 'astro:content'
import { scenes, site } from '../data/site.js'
import { repository, ui } from '../data/ui.js'

export async function GET() {
  const guides = (await getCollection('guides')).filter(({ id }) => id.startsWith('en/'))
  const text = [
    '# Slowlight',
    '',
    `> ${ui.en.home.description}`,
    '',
    'Each wallpaper is one WGSL shader with a header of palettes. A Rust program (wgpu) runs it behind the desktop icons, and the same file runs on the website. MIT licence. No network access, no statistics.',
    '',
    '## Guides',
    ...guides.map(({ id, data }) => `- [${data.heading}](${site}/${id.slice(3)}/): ${data.description}`),
    `- [Questions and answers](${site}/faq/)`,
    `- [Source code](${repository})`,
    '',
    '## Wallpapers',
    ...scenes.map((scene) => `- [${scene.name}](${site}/wallpapers/${scene.id}/): ${scene.en.summary} Palettes: ${scene.palettes.map(({ title }) => title).join(', ')}.`),
    '',
  ]
  return new Response(text.join('\n'))
}
