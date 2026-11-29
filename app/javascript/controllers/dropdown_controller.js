import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["panel", "button", "pill", "label", "chevron", "clearButton", "option"]
  static values = { title: String }

  connect() {
    this.onOutsideClick = (event) => {
      if (!this.element.contains(event.target)) this.close()
    }
    this.onEscape = (event) => {
      if (event.key === "Escape") this.close()
    }
    document.addEventListener("click", this.onOutsideClick)
    document.addEventListener("keydown", this.onEscape)
  }

  disconnect() {
    document.removeEventListener("click", this.onOutsideClick)
    document.removeEventListener("keydown", this.onEscape)
  }

  toggle() {
    this.panelTarget.hidden ? this.open() : this.close()
  }

  open() {
    this.panelTarget.hidden = false
    this.buttonTarget.setAttribute("aria-expanded", "true")
  }

  close() {
    this.panelTarget.hidden = true
    this.buttonTarget.setAttribute("aria-expanded", "false")
  }

  clear() {
    this.optionTargets.forEach((box) => (box.checked = false))
    this.update()
    this.element.closest("form").requestSubmit()
  }

  update() {
    const checked = this.optionTargets.filter((box) => box.checked)

    let text = this.titleValue
    if (checked.length === 1) text += `: ${checked[0].dataset.label}`
    if (checked.length > 1) text += `: ${checked.length}`

    this.labelTarget.textContent = text
    this.buttonTarget.title = text
    this.pillTarget.toggleAttribute("data-active", checked.length > 0)
    this.clearButtonTarget.classList.toggle("hidden", checked.length === 0)
    this.chevronTarget.classList.toggle("hidden", checked.length > 0)
  }
}