# frozen_string_literal: true

# This migration comes from bpmn_js_rails (originally 20260506200000)
class CreateBpmnJsRailsElementTemplates < ActiveRecord::Migration[8.1]
  def change
    create_table :bpmn_js_rails_element_templates do |t|
      t.string :name, null: false
      t.string :template_id, null: false
      t.text :description
      t.json :schema, null: false

      t.timestamps
    end

    add_index :bpmn_js_rails_element_templates, :name
    add_index :bpmn_js_rails_element_templates, :template_id, unique: true
  end
end
