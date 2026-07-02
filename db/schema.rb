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

ActiveRecord::Schema[8.1].define(version: 2026_07_01_075233) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "tags", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.boolean "system"
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_tags_on_name", unique: true
  end

  create_table "tags_tasks", id: false, force: :cascade do |t|
    t.bigint "tag_id", null: false
    t.bigint "task_id", null: false
    t.index ["tag_id", "task_id"], name: "index_tags_tasks_on_tag_id_and_task_id"
    t.index ["task_id", "tag_id"], name: "index_tags_tasks_on_task_id_and_tag_id", unique: true
  end

  create_table "task_instances", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.date "occurrence_date", null: false
    t.text "overridden_description"
    t.string "overridden_title"
    t.datetime "rescheduled_at"
    t.string "status", default: "pending", null: false
    t.bigint "task_id", null: false
    t.datetime "updated_at", null: false
    t.index ["occurrence_date"], name: "index_task_instances_on_occurrence_date"
    t.index ["task_id", "occurrence_date"], name: "index_task_instances_on_task_id_and_occurrence_date", unique: true
    t.index ["task_id"], name: "index_task_instances_on_task_id"
  end

  create_table "task_tags", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "tag_id", null: false
    t.bigint "task_id", null: false
    t.datetime "updated_at", null: false
    t.index ["tag_id"], name: "index_task_tags_on_tag_id"
    t.index ["task_id", "tag_id"], name: "index_task_tags_on_task_id_and_tag_id", unique: true
    t.index ["task_id"], name: "index_task_tags_on_task_id"
  end

  create_table "tasks", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.date "end_date"
    t.string "even_odd_type"
    t.integer "recurrence_interval"
    t.string "recurrence_type", default: "single", null: false
    t.jsonb "specific_dates", default: []
    t.date "start_date"
    t.string "status"
    t.string "title"
    t.datetime "updated_at", null: false
    t.index ["recurrence_type"], name: "index_tasks_on_recurrence_type"
  end

  add_foreign_key "task_instances", "tasks", on_delete: :cascade
  add_foreign_key "task_tags", "tags", on_delete: :cascade
  add_foreign_key "task_tags", "tasks", on_delete: :cascade
end
