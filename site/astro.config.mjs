/* Static pages, scripts and styles as files, so that the content security policy needs no exception. */
import { defineConfig } from 'astro/config'

export default defineConfig({
  site: 'https://slowlight.dawidolko.pl',
  trailingSlash: 'always',
  build: { inlineStylesheets: 'never', format: 'directory' },
  markdown: { syntaxHighlight: false },
  devToolbar: { enabled: false },
  vite: {
    build: { assetsInlineLimit: 0 },
    server: { fs: { allow: ['..'] } },
  },
})
