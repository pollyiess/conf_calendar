import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  submit() {
    this.element.requestSubmit()
  }

  reset() {
    this.element.querySelectorAll("input[type=checkbox]").forEach((box) => (box.checked = false))

    this.element
      .querySelectorAll("[data-controller~='dropdown']")
      .forEach((dropdown) => dropdown.dispatchEvent(new CustomEvent("filters:reset")))

    this.element.requestSubmit()
  }
}