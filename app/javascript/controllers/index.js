// Import and register all your controllers from the importmap via controllers/**/*_controller
import { application } from "controllers/application"
import { eagerLoadControllersFrom } from "@hotwired/stimulus-loading"
import { registerFuiControllers } from "ui"
import { registerBpmnJsControllers } from "bpmn_js_rails"

registerFuiControllers(application)
registerBpmnJsControllers(application)
eagerLoadControllersFrom("controllers", application)
