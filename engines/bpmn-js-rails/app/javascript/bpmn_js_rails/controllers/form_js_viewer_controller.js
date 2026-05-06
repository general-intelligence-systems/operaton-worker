import { Controller } from "@hotwired/stimulus"
import { Form } from "bpmn_js_rails/form_viewer"

// Connects to data-controller="form-js-viewer"
//
// Values:
//   schema (Object) - the form-js JSON schema
//   data   (Object) - initial form data to populate fields
//
// Lifecycle:
//   connect:    creates the Form instance, imports schema + data
//   disconnect: destroys it (cleans up DOM + listeners)
//
// Events dispatched on the controller element:
//   form-js-viewer:loaded  - { detail: { warnings } }
//   form-js-viewer:submit  - { detail: { data, errors } }
//   form-js-viewer:changed - { detail: { data } }
//
export default class extends Controller {
  static values = {
    schema: { type: Object, default: { type: "default", components: [] } },
    data:   { type: Object, default: {} }
  }

  async connect() {
    this.form = new Form({
      container: this.element
    })

    try {
      const result = await this.form.importSchema(this.schemaValue, this.dataValue)
      this.dispatch("loaded", { detail: { warnings: result.warnings } })
    } catch (err) {
      console.error("[bpmn-js-rails] Failed to import form schema:", err)
    }

    this.form.on("submit", (event) => {
      this.dispatch("submit", { detail: { data: event.data, errors: event.errors } })
    })

    this.form.on("changed", (event) => {
      this.dispatch("changed", { detail: { data: event.data } })
    })
  }

  disconnect() {
    if (this.form) {
      this.form.destroy()
      this.form = null
    }
  }
}
