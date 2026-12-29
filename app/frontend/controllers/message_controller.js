import { Controller } from '@hotwired/stimulus'

// Removes a message when the user closes it.
export default class extends Controller {
  close() {
    this.element.remove()
  }
}
