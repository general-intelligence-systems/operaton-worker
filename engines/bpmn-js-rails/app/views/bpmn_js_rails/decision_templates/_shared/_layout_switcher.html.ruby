Dropdown(inline: true, placeholder: "Decision Templates", action: "hide") {
  MenuItem(href: url_for(request.query_parameters.merge(layout_view: "table")), icon: "table", data: { turbo: false }) { text "Table" }
  MenuItem(href: url_for(request.query_parameters.merge(layout_view: "list")), icon: "list", data: { turbo: false }) { text "List" }
}
