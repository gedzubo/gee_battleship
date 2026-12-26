import { Controller } from '@hotwired/stimulus'

// Opens a <dialog>. The browser handles closing it, with the Close button or Escape.
export default class extends Controller {
  static targets = ['dialog']

  open() {
    this.dialogTarget.showModal()
  }
}
