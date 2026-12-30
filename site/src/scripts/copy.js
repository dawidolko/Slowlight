/* Copies the commands next to a button. */
document.querySelectorAll('[data-copy]').forEach((button) => {
  const label = button.textContent
  button.hidden = !navigator.clipboard
  button.addEventListener('click', async () => {
    await navigator.clipboard.writeText(button.parentElement.querySelector('pre').textContent)
    button.textContent = button.dataset.copy
    setTimeout(() => (button.textContent = label), 2000)
  })
})
