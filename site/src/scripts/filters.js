/* The filters of the gallery. The choice is kept in the address, the favourites in this browser. */
const form = document.querySelector('[data-filters]')
const cards = [...document.querySelectorAll('[data-scene-card]')]
const KEY = 'slowlight-favourites'

function readKept() {
  try {
    const list = JSON.parse(localStorage.getItem(KEY) ?? '[]')
    return new Set(Array.isArray(list) ? list : [])
  } catch {
    return new Set()
  }
}

function start() {
  const words = JSON.parse(form.dataset.words)
  const kept = readKept()
  const names = ['mood', 'colour', 'light', 'favourites']
  const surprise = form.querySelector('[data-surprise]')
  const clear = form.querySelector('[data-clear]')
  const values = () => Object.fromEntries(names.map((name) => [name, new FormData(form).get(name) ?? '']))

  /* A card shows the palette of the chosen colour, in the chosen light, and its link opens the same. */
  function dress(card, colour, light) {
    const { sceneCard: id, colours } = card.dataset
    const list = JSON.parse(colours)
    const at = colour ? list.findIndex(([, one]) => one === colour) : 0
    if (at < 0) return false
    /* A wallpaper whose own hour is a dark one has no second picture for the night. */
    const late = card.dataset.night ? light : ''
    const state = `${at}${late}`
    if (state !== (card.dataset.state ?? '0')) {
      const picture = (width) => `/stills/${id}-${list[at][0]}${late && '-night'}-animated-wallpaper-${width}w.webp`
      const image = card.querySelector('img')
      image.srcset = [640, 1280].map((width) => `${picture(width)} ${width}w`).join(', ')
      image.src = picture(1280)
      card.dataset.state = state
      card.dataset.palette = at
      card.dataset.light = late || 'hour'
      const query = new URLSearchParams({ ...(at && { palette: list[at][0] }), ...(light && { hour: card.dataset.night ?? card.dataset.hour }) })
      const link = card.querySelector('a')
      link.search = query
    }
    return true
  }

  function apply() {
    const { mood, colour, light, favourites } = values()
    let count = 0
    for (const card of cards) {
      const fits = (!mood || card.dataset.moods.split(' ').includes(mood)) && dress(card, colour, light) && (!favourites || kept.has(card.dataset.sceneCard))
      card.hidden = !fits
      count += fits
    }
    const none = favourites && !mood && !colour ? words.noneKept : words.none
    form.querySelector('[data-count]').textContent = count ? words.count.replace('{count}', count) : none
    surprise.disabled = !count
    clear.hidden = !(mood || colour || light || favourites)
  }

  function remember() {
    const query = new URLSearchParams(Object.entries(values()).filter(([, value]) => value))
    history.replaceState(null, '', location.pathname + (query.size ? `?${query}` : ''))
    apply()
  }

  const wish = new URLSearchParams(location.search)
  for (const name of names) {
    const input = [...form.elements].find((one) => one.name === name && one.value && one.value === wish.get(name))
    if (input) input.checked = true
  }
  form.addEventListener('change', remember)
  form.addEventListener('submit', (event) => event.preventDefault())
  clear.addEventListener('click', () => {
    form.reset()
    remember()
    form.querySelector('input').focus()
  })
  surprise.addEventListener('click', () => {
    const seen = cards.filter((card) => !card.hidden)
    location.href = seen[Math.floor(Math.random() * seen.length)].querySelector('a').href
  })
  for (const card of cards) {
    const heart = card.querySelector('[data-keep]')
    const id = card.dataset.sceneCard
    heart.setAttribute('aria-pressed', kept.has(id))
    heart.hidden = false
    heart.addEventListener('click', () => {
      if (!kept.delete(id)) kept.add(id)
      heart.setAttribute('aria-pressed', kept.has(id))
      localStorage.setItem(KEY, JSON.stringify([...kept]))
      if (values().favourites) apply()
    })
  }
  form.hidden = false
  apply()
}

if (form) start()
