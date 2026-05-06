Wrapper(
  id: "item-list-panel",
  data: {
    turbo_permanent: true,
    controller: "fui-item-list",
    "fui-item-list-selected-id-value": @decision&.id.to_i
  },
  style: "height: 100%; min-height: 0;"
) {
  Wrapper(html_class: "resource-list-header") {
    HStack(spacing: 8, justify: "between", align: "center") {
      Partial("bpmn_js_rails/decisions/_shared/layout_switcher")

      HStack(spacing: 6, justify: "end", align: "center") {
        Button(size: :mini, variant: :primary, icon: "plus", href: new_decision_path)
      }
    }
  }

  ResourceListBlock(
    search_url:        decisions_path,
    search_query:      @q,
    search_predicate:  "name_cont",
    search_placeholder: "Search decisions\u2026",
    resources:         @decisions,
    item_partial:      "bpmn_js_rails/decisions/_shared/decision_card",
    item_local:        "decision",
    turbo_frame:       "decisions-list"
  )
}
