/* Opens the commands of the visitor's own system. Without scripts all three are visible. */
const box = document.querySelector('[data-tabs]')
const system = /Windows/.test(navigator.userAgent) ? 'windows' : /Linux|Android/.test(navigator.userAgent) ? 'linux' : 'macos'
const pick = (name) => box.querySelectorAll('[data-tab]').forEach((part) => (part.hidden = part.dataset.tab !== name))

if (box) {
  const choice = box.querySelector('fieldset')
  choice.hidden = false
  choice.querySelector(`[value=${system}]`).checked = true
  choice.addEventListener('change', (event) => pick(event.target.value))
  pick(system)
}
