# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_05_06_131400) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "bpmn_js_rails_decision_templates", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.text "xml", null: false
    t.index ["name"], name: "index_bpmn_js_rails_decision_templates_on_name"
  end

  create_table "bpmn_js_rails_decisions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "decision_template_id"
    t.text "description"
    t.string "name", null: false
    t.string "status", default: "draft", null: false
    t.datetime "updated_at", null: false
    t.text "xml", null: false
    t.index ["decision_template_id"], name: "index_bpmn_js_rails_decisions_on_decision_template_id"
    t.index ["status"], name: "index_bpmn_js_rails_decisions_on_status"
  end

  create_table "bpmn_js_rails_element_templates", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.string "name", null: false
    t.json "schema", null: false
    t.string "template_id", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_bpmn_js_rails_element_templates_on_name"
    t.index ["template_id"], name: "index_bpmn_js_rails_element_templates_on_template_id", unique: true
  end

  create_table "bpmn_js_rails_form_submissions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.json "data", default: {}, null: false
    t.bigint "form_version_id", null: false
    t.string "status", default: "draft", null: false
    t.datetime "submitted_at"
    t.datetime "updated_at", null: false
    t.index ["form_version_id"], name: "index_bpmn_js_rails_form_submissions_on_form_version_id"
    t.index ["status"], name: "index_bpmn_js_rails_form_submissions_on_status"
  end

  create_table "bpmn_js_rails_form_templates", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.string "name", null: false
    t.json "schema", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_bpmn_js_rails_form_templates_on_name"
  end

  create_table "bpmn_js_rails_form_versions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "form_id", null: false
    t.json "schema", null: false
    t.datetime "updated_at", null: false
    t.integer "version_number", null: false
    t.index ["form_id", "version_number"], name: "idx_on_form_id_version_number_b99cea5c42", unique: true
    t.index ["form_id"], name: "index_bpmn_js_rails_form_versions_on_form_id"
  end

  create_table "bpmn_js_rails_forms", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "deleted_at"
    t.text "description"
    t.bigint "form_template_id"
    t.string "name", null: false
    t.json "schema", default: {"type" => "default", "components" => []}, null: false
    t.string "status", default: "draft", null: false
    t.datetime "updated_at", null: false
    t.index ["deleted_at"], name: "index_bpmn_js_rails_forms_on_deleted_at"
    t.index ["form_template_id"], name: "index_bpmn_js_rails_forms_on_form_template_id"
    t.index ["status"], name: "index_bpmn_js_rails_forms_on_status"
  end

  create_table "bpmn_js_rails_process_templates", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.text "xml", null: false
    t.index ["name"], name: "index_bpmn_js_rails_process_templates_on_name"
  end

  create_table "bpmn_js_rails_processes", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.string "name", null: false
    t.bigint "process_template_id"
    t.string "status", default: "draft", null: false
    t.string "type"
    t.datetime "updated_at", null: false
    t.text "xml", null: false
    t.index ["process_template_id"], name: "index_bpmn_js_rails_processes_on_process_template_id"
    t.index ["status"], name: "index_bpmn_js_rails_processes_on_status"
  end

  add_foreign_key "bpmn_js_rails_decisions", "bpmn_js_rails_decision_templates", column: "decision_template_id"
  add_foreign_key "bpmn_js_rails_form_submissions", "bpmn_js_rails_form_versions", column: "form_version_id"
  add_foreign_key "bpmn_js_rails_form_versions", "bpmn_js_rails_forms", column: "form_id"
  add_foreign_key "bpmn_js_rails_forms", "bpmn_js_rails_form_templates", column: "form_template_id"
  add_foreign_key "bpmn_js_rails_processes", "bpmn_js_rails_process_templates", column: "process_template_id"
end
