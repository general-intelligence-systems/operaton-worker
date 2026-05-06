if current_layout == "list"
  Grid(style: "height: 100%; margin: 0;") {
    Column(width: 5, style: "padding: 0 !important;") {
      Partial("bpmn_js_rails/process_templates/_layout/list")
    }
    Column(width: 11, style: "padding: 0 !important;") {
      if @process_template&.persisted?
        content_for(:head) { bpmn_js_assets(:viewer) }
        Partial("show")
      else
        Segment {
          Header(size: :h2) { text "No process templates" }
          Paragraph { text "Select a template from the list or create one." }
          Button(color: :green, icon: "plus", href: new_process_template_path, data: { turbo_frame: "modal" }) { text "New Template" }
        }
      end
    }
  }
else
  Menu(attached: "top") {
    MenuItem(dropdown: true) {
      text "Process Templates"
      Icon(name: "dropdown")
      SubMenu {
        MenuItem(href: url_for(request.query_parameters.merge(layout_view: "table")), icon: "table", data: { turbo: false }) { text "Table" }
        MenuItem(href: url_for(request.query_parameters.merge(layout_view: "list")), icon: "list", data: { turbo: false }) { text "List" }
      }
    }

    MenuItem(href: new_process_template_path, icon: "plus") { text "New Template" }
  }

  Partial("bpmn_js_rails/process_templates/_layout/table")
end
