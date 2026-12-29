import { Turbo } from '@hotwired/turbo-rails'

const { session, navigator } = Turbo
const refresh = session.debouncedRefresh
let submitting = false
let postponed

// Turbo ignores a refresh that arrives while a page is loading, which could leave the page out of date.
// One that runs while a form is being sent cancels the form, and the user never sees its answer.
// Wait for either to finish, then refresh. Turbo skips it if the user has moved on to another page.
//
// Turbo waits a moment before each refresh, in case more arrive. Check after that wait, because the user
// may have sent a form in the meantime.
session.debouncedRefresh = function (...args) {
  if (submitting || navigator.currentVisit) {
    postponed = args
  } else {
    refresh.apply(this, args)
  }
}
// Setting the wait, even to the same value, makes Turbo use the function above.
session.pageRefreshDebouncePeriod = session.pageRefreshDebouncePeriod

document.addEventListener('turbo:submit-start', () => (submitting = true))

document.addEventListener('turbo:submit-end', ({ detail }) => {
  // The form isn't finished until the page it redirects to has loaded.
  if (!detail.fetchResponse?.redirected) finish()
})

document.addEventListener('turbo:load', finish)

function finish() {
  submitting = false
  if (postponed) session.refresh(...postponed)
  postponed = undefined
}
