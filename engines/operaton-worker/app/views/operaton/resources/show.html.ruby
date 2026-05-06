Menu(attached: "top") {
  BackButton(href: operaton.resource_index_path(resource: @resource_name), icon: "arrow left")
  MenuItem(header: true) { text "#{resource_title(@resource_name)}: #{@item["id"] || @item["name"] || params[:id]}" }
  if Operaton::SchemaFields::UPDATE_DTOS.key?(@resource_name)
    SubMenu(position: "right") {
      MenuItem(href: operaton.resource_edit_path(resource: @resource_name, id: params[:id]), icon: "edit") { text "Edit" }
    }
  end
}

if @error.present?
  Message(color: :red, attached: true) {
    Paragraph { text @error }
  }
end

Segment(attached: "bottom") {
  Table(celled: true, definition: true, compact: true) { |c|
    c.header {
      TableRow {
        TableCell(heading: true) { text "Field" }
        TableCell(heading: true) { text "Value" }
      }
    }

    (@item.is_a?(Hash) ? @item : {}).each do |key, value|
      TableRow {
        TableCell { Header(size: :h5) { text key } }
        TableCell {
          case value
          when Hash
            Pre { text JSON.pretty_generate(value) }
          when Array
            Pre { text JSON.pretty_generate(value) }
          when TrueClass, FalseClass
            Label(color: value ? "green" : "grey") { text value.to_s }
          when NilClass
            Text(color: "grey") { text "null" }
          else
            text value.to_s
          end
        }
      }
    end
  }
}
