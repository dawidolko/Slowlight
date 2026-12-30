/* Small rules for the texts of the pages: no lone letter at the end of a line, and `code` inside a sentence. */

const lone = /(^|[\s(„])([aiouwz]) /giu

/* Polish does not leave a word of one letter at the end of a line, so a hard space ties it to the next one. */
export const tie = (text) => text.replace(lone, '$1$2\u00a0').replace(lone, '$1$2\u00a0')

export function tieAll(value) {
  if (typeof value === 'string') return tie(value)
  if (Array.isArray(value)) return value.map(tieAll)
  if (value && typeof value === 'object') return Object.fromEntries(Object.entries(value).map(([key, one]) => [key, tieAll(one)]))
  return value
}

const safe = { '&': '&amp;', '<': '&lt;', '>': '&gt;' }

/* A sentence of ours as HTML: `slowlight stop` becomes code. */
export const rich = (text) => text.replace(/[&<>]/g, (one) => safe[one]).replace(/`([^`]+)`/g, '<code>$1</code>')
export const bare = (text) => text.replaceAll('`', '')
