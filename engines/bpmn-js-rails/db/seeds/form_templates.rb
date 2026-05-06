# frozen_string_literal: true

contact_form_schema = {
  "type" => "default",
  "components" => [
    {
      "key" => "firstName",
      "label" => "First Name",
      "type" => "textfield",
      "validate" => { "required" => true }
    },
    {
      "key" => "lastName",
      "label" => "Last Name",
      "type" => "textfield",
      "validate" => { "required" => true }
    },
    {
      "key" => "email",
      "label" => "Email",
      "type" => "textfield",
      "validate" => { "required" => true, "pattern" => "^[^@]+@[^@]+$" }
    },
    {
      "key" => "message",
      "label" => "Message",
      "type" => "textarea"
    },
    {
      "key" => "submit",
      "label" => "Submit",
      "type" => "button",
      "action" => "submit"
    }
  ]
}

approval_form_schema = {
  "type" => "default",
  "components" => [
    {
      "key" => "requestTitle",
      "label" => "Request Title",
      "type" => "textfield",
      "validate" => { "required" => true }
    },
    {
      "key" => "amount",
      "label" => "Amount",
      "type" => "number",
      "validate" => { "required" => true, "min" => 0 }
    },
    {
      "key" => "justification",
      "label" => "Justification",
      "type" => "textarea",
      "validate" => { "required" => true }
    },
    {
      "key" => "decision",
      "label" => "Decision",
      "type" => "select",
      "values" => [
        { "label" => "Approve", "value" => "approved" },
        { "label" => "Reject", "value" => "rejected" },
        { "label" => "Request More Info", "value" => "needs_info" }
      ],
      "validate" => { "required" => true }
    },
    {
      "key" => "comments",
      "label" => "Reviewer Comments",
      "type" => "textarea"
    },
    {
      "key" => "submit",
      "label" => "Submit Decision",
      "type" => "button",
      "action" => "submit"
    }
  ]
}

BpmnJsRails::FormTemplate.find_or_create_by!(name: "Contact Form") do |t|
  t.description = "A simple contact form with name, email, and message fields"
  t.schema = contact_form_schema
end

BpmnJsRails::FormTemplate.find_or_create_by!(name: "Approval Form") do |t|
  t.description = "A form for reviewing and approving/rejecting requests"
  t.schema = approval_form_schema
end

puts "  Seeded 2 form templates"
