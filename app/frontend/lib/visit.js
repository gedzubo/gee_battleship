import { Turbo } from '@hotwired/turbo-rails'

// Lets Rails move an open page elsewhere: <turbo-stream action="visit" url="/matches/1">.
Turbo.StreamActions.visit = function () {
  Turbo.visit(this.getAttribute('url'))
}
