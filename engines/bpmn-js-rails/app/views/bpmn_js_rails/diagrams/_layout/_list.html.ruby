Wrapper(
  id: "item-list-panel",
  data: {
    turbo_permanent: true,
    controller: "fui-item-list",
    "fui-item-list-selected-id-value": @diagram&.id.to_i
  },
  style: "height: 100%; min-height: 0;"
) {
  Wrapper(html_class: "resource-list-header") {
    HStack(spacing: 8, justify: "between", align: "center") {
      Partial("bpmn_js_rails/diagrams/_shared/layout_switcher")

      HStack(spacing: 6, justify: "end", align: "center") {
        Button(size: :mini, variant: :primary, icon: "plus", href: new_diagram_path)
      }
    }
  }

  ResourceListBlock(
    search_url:        diagrams_path,
    search_query:      @q,
    search_predicate:  "name_cont",
    search_placeholder: "Search diagrams\u2026",
    resources:         @processes,
    item_partial:      "bpmn_js_rails/diagrams/_shared/diagram_card",
    item_local:        "diagram",
    turbo_frame:       "diagrams-list"
  )
}
