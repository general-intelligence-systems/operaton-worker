DocType()
Html {
  Head {
    Title { text(content_for(:title) || "Operaton Worker") }
    Meta(name: "viewport", content: "width=device-width,initial-scale=1")
    Meta(name: "apple-mobile-web-app-capable", content: "yes")
    Meta(name: "application-name", content: "Operaton Worker")
    Meta(name: "mobile-web-app-capable", content: "yes")
    CsrfMetaTags()
    CspMetaTag()

    ContentFor(:head)

    Link(rel: "icon", href: "/icon.png", type: "image/png")
    Link(rel: "icon", href: "/icon.svg", type: "image/svg+xml")
    Link(rel: "apple-touch-icon", href: "/icon.png")

    StylesheetLink("semantic.min", "data-turbo-track": "reload")
    JavascriptImportmap()
  }
  Body {
    Container {
      text yield
    }
  }
}
