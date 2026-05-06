# ── Main registration module ──────────────────────────────────────
pin "bpmn_js_rails", to: "bpmn_js_rails/index.js"

# ── Entrypoints (esbuild-bundled npm packages) ───────────────────
#
# Raw bpmn-js (without Camunda extensions)
pin "bpmn_js_rails/modeler", to: "bpmn_js_rails/modeler.js"
pin "bpmn_js_rails/viewer", to: "bpmn_js_rails/viewer.js"
pin "bpmn_js_rails/plain_viewer", to: "bpmn_js_rails/plain_viewer.js"
#
# Camunda Platform distributions (bpmn-js + all Camunda modules bundled together)
pin "bpmn_js_rails/bpmn_modeler", to: "bpmn_js_rails/bpmn_modeler.js"
pin "bpmn_js_rails/bpmn_viewer", to: "bpmn_js_rails/bpmn_viewer.js"
pin "bpmn_js_rails/bpmn_navigated_viewer", to: "bpmn_js_rails/bpmn_navigated_viewer.js"
#
# Individual modules (for advanced/granular use)
pin "bpmn_js_rails/properties_panel", to: "bpmn_js_rails/properties_panel.js"
pin "bpmn_js_rails/element_templates", to: "bpmn_js_rails/element_templates.js"
pin "bpmn_js_rails/element_template_chooser", to: "bpmn_js_rails/element_template_chooser.js"
pin "bpmn_js_rails/native_copy_paste", to: "bpmn_js_rails/native_copy_paste.js"
pin "bpmn_js_rails/inherits_browser", to: "bpmn_js_rails/inherits_browser.js"
pin "bpmn_js_rails/minimap", to: "bpmn_js_rails/minimap.js"
pin "bpmn_js_rails/grid", to: "bpmn_js_rails/grid.js"
pin "bpmn_js_rails/origin", to: "bpmn_js_rails/origin.js"
pin "bpmn_js_rails/align_to_origin", to: "bpmn_js_rails/align_to_origin.js"
pin "bpmn_js_rails/executable_fix", to: "bpmn_js_rails/executable_fix.js"
pin "bpmn_js_rails/copy_as_image", to: "bpmn_js_rails/copy_as_image.js"
pin "bpmn_js_rails/camunda_behaviors", to: "bpmn_js_rails/camunda_behaviors.js"
pin "bpmn_js_rails/variable_resolver", to: "bpmn_js_rails/variable_resolver.js"
pin "bpmn_js_rails/color_picker", to: "bpmn_js_rails/color_picker.js"
pin "bpmn_js_rails/create_append_anything", to: "bpmn_js_rails/create_append_anything.js"
pin "bpmn_js_rails/element_template_icon_renderer", to: "bpmn_js_rails/element_template_icon_renderer.js"
pin "bpmn_js_rails/camunda_moddle", to: "bpmn_js_rails/camunda_moddle.js"
pin "bpmn_js_rails/model_util", to: "bpmn_js_rails/model_util.js"
pin "bpmn_js_rails/min_dash", to: "bpmn_js_rails/min_dash.js"
#
# Form-js and DMN
pin "bpmn_js_rails/form_viewer", to: "bpmn_js_rails/form_viewer.js"
pin "bpmn_js_rails/form_editor", to: "bpmn_js_rails/form_editor.js"
pin "bpmn_js_rails/form_playground", to: "bpmn_js_rails/form_playground.js"
pin "bpmn_js_rails/dmn_viewer", to: "bpmn_js_rails/dmn_viewer.js"
pin "bpmn_js_rails/dmn_modeler", to: "bpmn_js_rails/dmn_modeler.js"

# ── Stimulus controllers (un-bundled) ────────────────────────────
pin "bpmn_js_rails/controllers/bpmn_js_viewer_controller", to: "bpmn_js_rails/controllers/bpmn_js_viewer_controller.js"
pin "bpmn_js_rails/controllers/bpmn_js_modeler_controller", to: "bpmn_js_rails/controllers/bpmn_js_modeler_controller.js"
pin "bpmn_js_rails/controllers/form_js_viewer_controller", to: "bpmn_js_rails/controllers/form_js_viewer_controller.js"
pin "bpmn_js_rails/controllers/form_js_editor_controller", to: "bpmn_js_rails/controllers/form_js_editor_controller.js"
pin "bpmn_js_rails/controllers/form_js_playground_controller", to: "bpmn_js_rails/controllers/form_js_playground_controller.js"
pin "bpmn_js_rails/controllers/dmn_js_viewer_controller", to: "bpmn_js_rails/controllers/dmn_js_viewer_controller.js"
pin "bpmn_js_rails/controllers/dmn_js_modeler_controller", to: "bpmn_js_rails/controllers/dmn_js_modeler_controller.js"
pin "bpmn_js_rails/controllers/form_submission_controller", to: "bpmn_js_rails/controllers/form_submission_controller.js"
