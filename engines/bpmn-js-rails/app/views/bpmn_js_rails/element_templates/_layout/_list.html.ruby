Wrapper(
  id: "item-list-panel",
  data: {
    turbo_permanent: true,
    controller: "fui-item-list",
    "fui-item-list-selected-id-value": @element_template&.id.to_i
  },
  style: "height: 100%; min-height: 0;"
) {
  Wrapper(html_class: "resource-list-header") {
    HStack(spacing: 8, justify: "between", align: "center") {
      Partial("bpmn_js_rails/element_templates/_shared/layout_switcher")

      HStack(spacing: 6, justify: "end", align: "center") {
        Button(size: :mini, variant: :primary, icon: "plus", href: new_element_template_path, data: { turbo_frame: "modal" })
      }
    }
  }

  ResourceListBlock(
    search_url:        element_templates_path,
    search_query:      @q,
    search_predicate:  "name_cont",
    search_placeholder: "Search templates\u2026",
    resources:         @element_templates,
    item_partial:      "bpmn_js_rails/element_templates/_shared/element_template_card",
    item_local:        "element_template",
    turbo_frame:       "element-templates-list"
  )
}
