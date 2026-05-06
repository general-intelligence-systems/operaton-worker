# This migration comes from bpmn_js_rails (originally 20260319000001)
class CreateBpmnJsRailsTables < ActiveRecord::Migration[8.1]
  def change
    # Templates (referenced by processes, decisions, forms)
    create_table :bpmn_js_rails_process_templates do |t|
      t.string :name, null: false
      t.text :description
      t.text :xml, null: false

      t.timestamps
    end

    add_index :bpmn_js_rails_process_templates, :name

    create_table :bpmn_js_rails_decision_templates do |t|
      t.string :name, null: false
      t.text :description
      t.text :xml, null: false

      t.timestamps
    end

    add_index :bpmn_js_rails_decision_templates, :name

    create_table :bpmn_js_rails_form_templates do |t|
      t.string :name, null: false
      t.text :description
      t.json :schema, null: false

      t.timestamps
    end

    add_index :bpmn_js_rails_form_templates, :name

    # Processes (BPMN diagrams)
    create_table :bpmn_js_rails_processes do |t|
      t.string :name, null: false
      t.text :description
      t.text :xml, null: false
      t.string :status, null: false, default: "draft"
      t.string :type
      t.references :process_template, null: true, foreign_key: { to_table: :bpmn_js_rails_process_templates }

      t.timestamps
    end

    add_index :bpmn_js_rails_processes, :status

    # Decisions (DMN)
    create_table :bpmn_js_rails_decisions do |t|
      t.string :name, null: false
      t.text :description
      t.text :xml, null: false
      t.string :status, null: false, default: "draft"
      t.references :decision_template, null: true, foreign_key: { to_table: :bpmn_js_rails_decision_templates }

      t.timestamps
    end

    add_index :bpmn_js_rails_decisions, :status

    # Forms
    create_table :bpmn_js_rails_forms do |t|
      t.string :name, null: false
      t.text :description
      t.json :schema, null: false, default: { type: "default", components: [] }
      t.string :status, null: false, default: "draft"
      t.datetime :deleted_at
      t.references :form_template, null: true, foreign_key: { to_table: :bpmn_js_rails_form_templates }

      t.timestamps
    end

    add_index :bpmn_js_rails_forms, :status
    add_index :bpmn_js_rails_forms, :deleted_at

    # Form versions
    create_table :bpmn_js_rails_form_versions do |t|
      t.references :form, null: false, foreign_key: { to_table: :bpmn_js_rails_forms }
      t.integer :version_number, null: false
      t.json :schema, null: false

      t.timestamps
    end

    add_index :bpmn_js_rails_form_versions, [:form_id, :version_number], unique: true

    # Form submissions
    create_table :bpmn_js_rails_form_submissions do |t|
      t.references :form_version, null: false, foreign_key: { to_table: :bpmn_js_rails_form_versions }
      t.json :data, null: false, default: {}
      t.string :status, null: false, default: "draft"
      t.datetime :submitted_at

      t.timestamps
    end

    add_index :bpmn_js_rails_form_submissions, :status
  end
end
