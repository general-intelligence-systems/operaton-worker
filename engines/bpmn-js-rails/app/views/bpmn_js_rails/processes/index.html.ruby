if current_layout == "list"
  Grid(style: "height: 100%; margin: 0;") {
    Column(width: 5, style: "padding: 0 !important;") {
      Partial("bpmn_js_rails/processes/_layout/list")
    }
    Column(width: 11, style: "padding: 0 !important;") {
      if @process&.persisted?
        content_for(:head) { bpmn_js_assets(:viewer) }
        Partial("show")
      else
        Segment {
          Header(size: :h2) { text "No processes" }
          Paragraph { text "Select a process from the list or create one." }
          Button(color: :green, icon: "plus", href: new_process_path, data: { turbo_frame: "modal" }) { text "New Process" }
        }
      end
    }
  }
else
  Menu(attached: "top") {
    MenuItem(dropdown: true) {
      text "Processes"
      Icon(name: "dropdown")
      SubMenu {
        MenuItem(href: url_for(request.query_parameters.merge(layout_view: "table")), icon: "table", data: { turbo: false }) { text "Table" }
        MenuItem(href: url_for(request.query_parameters.merge(layout_view: "list")), icon: "list", data: { turbo: false }) { text "List" }
      }
    }

    MenuItem(href: new_process_path, icon: "plus") { text "New Process" }
  }

  Partial("bpmn_js_rails/processes/_layout/table")
end
