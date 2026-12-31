/* Marks the part of a guide that is being read in the list "On this page". */
const links = [...document.querySelectorAll('.places a')]
const headings = links.map((link) => document.getElementById(decodeURIComponent(link.hash.slice(1))))

const mark = () => {
  const passed = headings.findLastIndex((heading) => heading.getBoundingClientRect().top < innerHeight / 3)
  const end = scrollY + innerHeight > document.documentElement.scrollHeight - 4
  const now = end ? links.length - 1 : Math.max(0, passed)
  links.forEach((link, i) => (i === now ? link.setAttribute('aria-current', 'location') : link.removeAttribute('aria-current')))
}
if (links.length) {
  let asked = false
  addEventListener('scroll', () => {
    if (asked) return
    asked = true
    requestAnimationFrame(() => {
      asked = false
      mark()
    })
  }, { passive: true })
  mark()
}
