Menu(attached: "top") {
  MenuItem(header: true) { text "Operaton REST API" }
}

Segment(attached: "bottom") {
  Table(celled: true, striped: true, selectable: true, rows: Operaton::ResourcesController::RESOURCES) { |c|
    c.column(:name, heading: "Resource") { |resource_name|
      LinkTo(href: operaton.resource_index_path(resource: resource_name)) {
        Text(weight: :bold) { text resource_title(resource_name) }
      }
    }
    c.column(:path, heading: "Path") { |resource_name|
      Label(basic: true) { text "/#{resource_name}" }
    }
  }
}
