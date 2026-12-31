/*
 * Remembers the language a visitor chose with the link in the header. English is
 * the default for everybody: the language of the browser is never asked, and an
 * address with a page in it always shows that page.
 */
const KEY = 'slowlight-language'

export const homeFor = (path, chosen) => (path === '/' && chosen === 'pl' ? '/pl/' : null)

if (globalThis.document) {
  const store = (code) => {
    try {
      localStorage.setItem(KEY, code)
    } catch {}
  }
  const chosen = () => {
    try {
      return localStorage.getItem(KEY)
    } catch {
      return null
    }
  }
  const home = homeFor(location.pathname, chosen())
  if (home) location.replace(home + location.search + location.hash)
  document.querySelectorAll('.language, [data-language]').forEach((link) => link.addEventListener('click', () => store(link.hreflang)))
}
