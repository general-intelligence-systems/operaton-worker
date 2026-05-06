Menu(attached: "top") {
  BackButton(href: operaton.rest_root_path, icon: "arrow left")
  MenuItem(header: true) { text resource_title(@resource_name) }
  if Operaton::SchemaFields::RESOURCE_DTOS.key?(@resource_name)
    MenuItem(href: operaton.resource_new_path(resource: @resource_name), icon: "plus") { text "New" }
  end
  MenuItem(position: "right") {
    Text(color: "grey") { text "#{@items.size} items" }
  }
}

if @error.present?
  Message(color: :red, attached: true) {
    Paragraph { text @error }
  }
end

columns = resource_columns(@items)

if @items.any?
  Segment(attached: "bottom") {
    Table(celled: true, striped: true, selectable: true, compact: true, rows: @items) { |c|
      columns.each do |col|
        c.column(col.to_sym, heading: col) { |item|
          value = item[col]
          if col == "id"
            LinkTo(href: operaton.resource_show_path(resource: @resource_name, id: value)) {
              Text(weight: :bold) { text value.to_s.truncate(40) }
            }
          else
            text value.to_s.truncate(60)
          end
        }
      end
    }
  }
else
  Segment(attached: "bottom", placeholder: true) {
    Header(size: :h3) { text "No #{resource_title(@resource_name)} found" }
  }
end
