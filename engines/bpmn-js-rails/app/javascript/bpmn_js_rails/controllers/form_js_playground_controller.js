import { Controller } from "@hotwired/stimulus"
import { Playground } from "bpmn_js_rails/form_playground"

// Connects to data-controller="form-js-playground"
//
// Values:
//   schema (Object) - the form-js JSON schema
//   data   (Object) - initial form data to populate fields
//
// Targets:
//   container   - the child div that the playground renders into (falls back to this.element)
//   schemaField - a hidden <input> that receives the serialised schema JSON
//                 on every change and before form submission
//
// Lifecycle:
//   connect:    creates the Playground instance
//   disconnect: destroys it
//
// Events dispatched on the controller element:
//   form-js-playground:ready   - { detail: { playground } }
//   form-js-playground:changed - after state sync
//
export default class extends Controller {
  static values = {
    schema: { type: Object, default: { type: "default", components: [] } },
    data:   { type: Object, default: {} }
  }

  static targets = ["container", "schemaField"]

  async connect() {
    const renderTarget = this.hasContainerTarget ? this.containerTarget : this.element

    this.playground = new Playground({
      container: renderTarget,
      schema: this.schemaValue,
      data: this.dataValue
    })

    this.playground.on("changed", () => {
      this._syncSchemaField()
      this.dispatch("changed")
    })

    // Also sync right before the enclosing <form> submits
    this._form = this.element.closest("form")
    if (this._form) {
      this._boundSubmitHandler = () => this._syncSchemaField()
      this._form.addEventListener("submit", this._boundSubmitHandler)
    }

    this.dispatch("ready", { detail: { playground: this.playground } })
  }

  getState() {
    if (!this.playground) return {}
    return this.playground.getState()
  }

  disconnect() {
    if (this._form && this._boundSubmitHandler) {
      this._form.removeEventListener("submit", this._boundSubmitHandler)
      this._boundSubmitHandler = null
      this._form = null
    }

    if (this.playground) {
      this.playground.destroy()
      this.playground = null
    }
  }

  _syncSchemaField() {
    if (!this.playground || !this.hasSchemaFieldTarget) return
    try {
      const { schema } = this.playground.getState()
      this.schemaFieldTarget.value = JSON.stringify(schema)
    } catch (_) {
      // playground may be mid-import; ignore
    }
  }
}
