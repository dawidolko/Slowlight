/* The window that turns the chosen wallpaper into one command for the visitor's system. */
const box = document.querySelector('[data-use-box]')
const code = box.querySelector('[data-command]')
const agent = navigator.userAgent
const files = 'https://github.com/dawidolko/Slowlight/releases/latest/download/'
const chosen = { id: '', palette: '', system: /Windows/.test(agent) ? 'windows' : /Linux|Android/.test(agent) ? 'linux' : 'macos' }

function write() {
  const { id, palette, system } = chosen
  const set = `set ${id} --palette ${palette}`
  code.textContent =
    system === 'windows'
      ? `curl.exe -LO ${files}slowlight-windows-x64.zip\ntar -xf slowlight-windows-x64.zip\n.\\slowlight.exe ${set}\n.\\slowlight.exe start`
      : `curl -L ${files}slowlight-${system === 'macos' ? 'macos-universal' : 'linux-x64'}.tar.gz | tar xz\n./slowlight ${set}\n./slowlight start`
  box.querySelectorAll('[data-for]').forEach((step) => (step.hidden = step.dataset.for !== system))
}

box.querySelector(`[value=${chosen.system}]`).checked = true
box.addEventListener('change', ({ target }) => {
  chosen.system = target.value
  write()
})
document.addEventListener('chosen', ({ detail }) => {
  Object.assign(chosen, { id: detail.id, palette: detail.palette })
  box.querySelector('[data-use-name]').textContent = detail.name
  write()
})
document.querySelectorAll('[data-use]').forEach((button) => button.addEventListener('click', () => box.showModal()))
