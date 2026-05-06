content_for(:head) { bpmn_js_assets(:viewer) }

if current_layout == "list"
  Grid(style: "height: 100%; margin: 0;") {
    Column(width: 5, style: "padding: 0 !important;") {
      Partial("bpmn_js_rails/process_templates/_layout/list")
    }
    Column(width: 11, style: "padding: 0 !important;") {
      Partial("show")
    }
  }
else
  Partial("show")
end
