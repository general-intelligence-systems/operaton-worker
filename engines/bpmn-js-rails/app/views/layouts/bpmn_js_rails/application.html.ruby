DocType()
Html {
  Head {
    Title { text(content_for(:title) || "BPMN") }
    Meta(name: "viewport", content: "width=device-width,initial-scale=1")
    CsrfMetaTags()
    CspMetaTag()

    ContentFor(:head)

    StylesheetLink("semantic.min", "data-turbo-track": "reload")
    output_buffer << fui_javascript_tags
    JavascriptImportmap()
  }
  Body {
    text yield
  }
}
