import { Turbo } from '@hotwired/turbo-rails'

const refresh = Turbo.StreamActions.refresh
let submitting = false
let postponed

// Turbo ignores a refresh that arrives while a page is loading, which could leave the page out of date.
// One that arrives while a form is being sent cancels the form, and the user never sees its answer.
// Wait for either to finish, then refresh, unless the user has moved on to another page.
Turbo.StreamActions.refresh = function () {
  if (submitting || Turbo.navigator.currentVisit) {
    postponed = { element: this, url: document.baseURI }
  } else {
    refresh.call(this)
  }
}

document.addEventListener('turbo:submit-start', () => (submitting = true))

document.addEventListener('turbo:submit-end', ({ detail }) => {
  // The form isn't finished until the page it redirects to has loaded.
  if (!detail.fetchResponse?.redirected) finish()
})

document.addEventListener('turbo:load', finish)

function finish() {
  submitting = false
  // Turbo still counts the page as loading during turbo:load.
  setTimeout(() => {
    const { element, url } = postponed ?? {}
    postponed = undefined
    if (element && document.baseURI === url) Turbo.StreamActions.refresh.call(element)
  })
}
