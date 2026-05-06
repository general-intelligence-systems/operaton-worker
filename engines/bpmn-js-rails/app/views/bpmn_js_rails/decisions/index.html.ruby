if current_layout == "list"
  Grid(style: "height: 100%; margin: 0;") {
    Column(width: 5, style: "padding: 0 !important;") {
      Partial("bpmn_js_rails/decisions/_layout/list")
    }
    Column(width: 11, style: "padding: 0 !important;") {
      if @decision&.persisted?
        content_for(:head) { dmn_js_assets(:viewer) }
        Partial("show")
      else
        Segment {
          Header(size: :h2) { text "No decisions" }
          Paragraph { text "Select a decision from the list or create one." }
          Button(color: :green, icon: "plus", href: new_decision_path) { text "New Decision" }
        }
      end
    }
  }
else
  Menu(attached: "top") {
    MenuItem(dropdown: true) {
      text "Decisions"
      Icon(name: "dropdown")
      SubMenu {
        MenuItem(href: url_for(request.query_parameters.merge(layout_view: "table")), icon: "table", data: { turbo: false }) { text "Table" }
        MenuItem(href: url_for(request.query_parameters.merge(layout_view: "list")), icon: "list", data: { turbo: false }) { text "List" }
      }
    }

    MenuItem(href: new_decision_path, icon: "plus") { text "New Decision" }
  }

  Partial("bpmn_js_rails/decisions/_layout/table")
end
