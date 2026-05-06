Header(size: :h1) { text "Operaton Worker" }

Header(size: :h3) { text "Workflow Builder" }
Wrapper(html_class: "ui cards") {
  Card(href: "/bpmn/processes", link: true) { |c|
    c.header { "BPMN Processes" }
    c.description { "Design, deploy, and run workflows" }
    nil
  }
  Card(href: "/bpmn/decisions", link: true) { |c|
    c.header { "DMN Decisions" }
    c.description { "Create and manage decision tables" }
    nil
  }
  Card(href: "/bpmn/forms", link: true) { |c|
    c.header { "Forms" }
    c.description { "Build and publish web forms" }
    nil
  }
  Card(href: "/bpmn/element_templates", link: true) { |c|
    c.header { "Element Templates" }
    c.description { "Manage service task element templates" }
    nil
  }
}

Header(size: :h3) { text "Operaton Apps" }
Wrapper(html_class: "ui cards") {
  Card(href: "http://localhost:8080/operaton/app/tasklist/", link: true) { |c|
    c.header { "Tasklist" }
    c.description { "Manage and complete user tasks" }
    nil
  }
  Card(href: "http://localhost:8080/operaton/app/cockpit/", link: true) { |c|
    c.header { "Cockpit" }
    c.description { "Monitor process instances and incidents" }
    nil
  }
  Card(href: "http://localhost:8080/operaton/app/admin/", link: true) { |c|
    c.header { "Admin" }
    c.description { "Manage users, groups, and authorizations" }
    nil
  }
  Card(href: "http://localhost:8080/operaton-welcome/index.html", link: true) { |c|
    c.header { "Welcome" }
    c.description { "Operaton welcome page" }
    nil
  }
}

Header(size: :h3) { text "API" }
Wrapper(html_class: "ui cards") {
  Card(href: @engine_url, link: true) { |c|
    c.header { "Engine REST API" }
    c.meta { @engine_url }
    c.description { "Operaton engine REST endpoints" }
    nil
  }
  Card(href: "/operaton/topics", link: true) { |c|
    c.header { "Worker Topics" }
    c.description { "Registered external task topics" }
    nil
  }
}
