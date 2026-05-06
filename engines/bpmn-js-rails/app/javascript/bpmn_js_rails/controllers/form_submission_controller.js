import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="form-submission"
//
// Wraps a form-js viewer and syncs changed data back to a hidden field
// so that Rails receives the submission data on form submit.
//
// Targets:
//   dataField - the hidden <input> that holds JSON data
//
// Listens for:
//   form-js-viewer:changed - updates the hidden field with new data
//   form-js-viewer:submit  - updates the hidden field with submitted data
//
export default class extends Controller {
  static targets = ["dataField"]

  dataChanged(event) {
    if (this.hasDataFieldTarget) {
      this.dataFieldTarget.value = JSON.stringify(event.detail.data || {})
    }
  }
}
