Wrapper(
  id: "item-list-panel",
  data: {
    turbo_permanent: true,
    controller: "fui-item-list",
    "fui-item-list-selected-id-value": @decision_template&.id.to_i
  },
  style: "height: 100%; min-height: 0;"
) {
  Wrapper(html_class: "resource-list-header") {
    HStack(spacing: 8, justify: "between", align: "center") {
      Partial("bpmn_js_rails/decision_templates/_shared/layout_switcher")

      HStack(spacing: 6, justify: "end", align: "center") {
        Button(size: :mini, variant: :primary, icon: "plus", href: new_decision_template_path, data: { turbo_frame: "modal" })
      }
    }
  }

  ResourceListBlock(
    search_url:        decision_templates_path,
    search_query:      @q,
    search_predicate:  "name_cont",
    search_placeholder: "Search templates\u2026",
    resources:         @decision_templates,
    item_partial:      "bpmn_js_rails/decision_templates/_shared/decision_template_card",
    item_local:        "decision_template",
    turbo_frame:       "decision-templates-list"
  )
}
