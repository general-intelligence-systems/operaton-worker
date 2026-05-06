Menu(attached: "top") {
  BackButton(href: processes_path(layout_view: "list"), icon: "arrow left")

  MenuItem(header: true) {
    text @process.name
  }

  MenuItem {
    Form(url: deploy_process_path(@process), method: :post, style: "display: inline;") {
      Button(size: :small, icon: "cloud upload", type: :submit) { text "Deploy" }
    }
  }

  if @process.published?
    MenuItem {
      Form(url: start_process_path(@process), method: :post, style: "display: inline;") {
        Button(size: :small, icon: "play", type: :submit) { text "Start" }
      }
    }
  end

  SubMenu(position: "right") {
    MenuItem(href: edit_process_path(@process), icon: "edit") { text "Edit" }
    MenuItem(href: new_process_path, icon: "plus", data: { turbo_frame: "modal" }) { text "New Process" }
    MenuItem {
      Form(url: save_as_template_process_path(@process), method: :post, style: "display: inline;") {
        Button(size: :small, icon: "bookmark", type: :submit) { text "Save as Template" }
      }
    }
  }
}
