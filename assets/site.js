const root = document.documentElement
try {
  root.classList.toggle('dark', localStorage.getItem('theme') === 'dark')
} catch {}

document.addEventListener('DOMContentLoaded', () => {
  for (const portrait of document.querySelectorAll('.portrait')) {
    portrait.onerror = () => { portrait.hidden = true }
    if (portrait.complete && !portrait.naturalWidth) portrait.hidden = true
  }
  const byId = id => document.getElementById(id)
  const theme = byId('theme')
  theme.hidden = false
  theme.setAttribute('aria-pressed', root.classList.contains('dark'))
  theme.onclick = () => {
    const dark = root.classList.toggle('dark')
    theme.setAttribute('aria-pressed', dark)
    try { localStorage.setItem('theme', dark ? 'dark' : 'light') } catch {}
  }

  if (!byId('tools')) return
  byId('tools').hidden = false
  const topic = byId('topic')
  const search = byId('search')
  const toggle = byId('toggle-search')
  const articles = [...document.querySelectorAll('.entry')]
  const normalize = text => text.toLowerCase().normalize('NFD').replace(/\p{M}/gu, '')
  function filter() {
    const query = normalize(search.value.trim())
    for (const article of articles) {
      article.hidden = (topic.value && topic.value !== article.dataset.topic) ||
        !normalize(article.textContent).includes(query)
    }
    byId('no-results').hidden = articles.some(article => !article.hidden)
  }
  topic.onchange = search.oninput = filter
  toggle.onclick = () => {
    search.hidden = !search.hidden
    toggle.setAttribute('aria-expanded', !search.hidden)
    if (search.hidden) {
      search.value = ''
      filter()
      toggle.focus()
    } else search.focus()
  }
  search.onkeydown = event => {
    if (event.key === 'Escape') {
      event.preventDefault()
      toggle.click()
    }
  }
  byId('reset').onclick = () => {
    topic.value = search.value = ''
    filter()
    const control = search.hidden ? topic : search
    control.focus()
  }
  if (search.value) toggle.click()
  filter()
})
