is_edit = @data&.dig("id").present?

Segment(raised: true) {
  Form(
    url: is_edit ? operaton.resource_show_path(resource: @resource_name, id: @data["id"]) : operaton.resource_index_path(resource: @resource_name),
    method: is_edit ? :patch : :post,
    data: { turbo_action: "replace", turbo_frame: "_top" }
  ) {
    @fields.each do |field|
      Partial(partial: "schema_field", locals: { field: field })
    end

    if @fields.any?
      Divider()
      Button(variant: :primary, type: :submit) {
        text is_edit ? "Save Changes" : "Create #{resource_title(@resource_name)}"
      }
      Button(type: :button, href: operaton.resource_index_path(resource: @resource_name)) { text "Cancel" }
    else
      Message(type: :info) {
        Paragraph { text "This resource has no schema-defined properties." }
      }
    end
  }
}
