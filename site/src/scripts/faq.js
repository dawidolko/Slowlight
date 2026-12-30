/* Filters the questions while somebody types, and hides the groups that become empty. */
const field = document.querySelector('[data-find]')

if (field) {
  const says = document.querySelector('[data-found]')
  const plain = (text) => text.toLowerCase().normalize('NFD').replace(/\p{M}/gu, '').replaceAll('ł', 'l')
  const questions = [...document.querySelectorAll('[data-question]')].map((box) => [box, plain(box.textContent)])
  field.addEventListener('input', () => {
    const words = plain(field.value).split(/\s+/).filter(Boolean)
    const count = questions.filter(([box, text]) => !(box.hidden = !words.every((word) => text.includes(word)))).length
    document.querySelectorAll('.group').forEach((group) => (group.hidden = !group.querySelector('[data-question]:not([hidden])')))
    says.textContent = !words.length ? '' : count ? says.dataset.found.replace('{count}', count) : says.dataset.nothing
  })
}
