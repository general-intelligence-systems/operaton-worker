import BpmnJsViewerController from "bpmn_js_rails/controllers/bpmn_js_viewer_controller"
import BpmnJsModelerController from "bpmn_js_rails/controllers/bpmn_js_modeler_controller"
import FormJsViewerController from "bpmn_js_rails/controllers/form_js_viewer_controller"
import FormJsEditorController from "bpmn_js_rails/controllers/form_js_editor_controller"
import FormJsPlaygroundController from "bpmn_js_rails/controllers/form_js_playground_controller"
import DmnJsViewerController from "bpmn_js_rails/controllers/dmn_js_viewer_controller"
import DmnJsModelerController from "bpmn_js_rails/controllers/dmn_js_modeler_controller"
import FormSubmissionController from "bpmn_js_rails/controllers/form_submission_controller"

// Register all bpmn-js-rails Stimulus controllers with the host application.
//
// Usage in your controllers/application.js:
//
//   import { Application } from "@hotwired/stimulus"
//   import { registerBpmnJsControllers } from "bpmn_js_rails"
//
//   const application = Application.start()
//   registerBpmnJsControllers(application)
//
export function registerBpmnJsControllers(application, overrides = {}) {
  application.register("bpmn-js-viewer", overrides.bpmnJsViewer || BpmnJsViewerController)
  application.register("bpmn-js-modeler", overrides.bpmnJsModeler || BpmnJsModelerController)
  application.register("form-js-viewer", overrides.formJsViewer || FormJsViewerController)
  application.register("form-js-editor", overrides.formJsEditor || FormJsEditorController)
  application.register("form-js-playground", overrides.formJsPlayground || FormJsPlaygroundController)
  application.register("dmn-js-viewer", overrides.dmnJsViewer || DmnJsViewerController)
  application.register("dmn-js-modeler", overrides.dmnJsModeler || DmnJsModelerController)
  application.register("form-submission", overrides.formSubmission || FormSubmissionController)
}

export {
  BpmnJsViewerController,
  BpmnJsModelerController,
  FormJsViewerController,
  FormJsEditorController,
  FormJsPlaygroundController,
  DmnJsViewerController,
  DmnJsModelerController,
  FormSubmissionController
}
