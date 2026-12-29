import { Turbo } from '@hotwired/turbo-rails'

const refresh = Turbo.StreamActions.refresh

// Turbo ignores a refresh that arrives while a page is loading, which could leave the page out of date.
// Wait for the page to finish, then refresh, unless the user has moved on to another page.
Turbo.StreamActions.refresh = function () {
  if (!Turbo.navigator.currentVisit) return refresh.call(this)

  const url = document.baseURI
  document.addEventListener(
    'turbo:load',
    () => {
      if (document.baseURI === url) refresh.call(this)
    },
    { once: true },
  )
}
