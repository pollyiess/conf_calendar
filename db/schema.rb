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

ActiveRecord::Schema[8.1].define(version: 2026_12_06_201018) do
  create_table "bookmarks", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "conference_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["conference_id"], name: "index_bookmarks_on_conference_id"
    t.index ["user_id", "conference_id"], name: "index_bookmarks_on_user_id_and_conference_id", unique: true
    t.index ["user_id"], name: "index_bookmarks_on_user_id"
  end

  create_table "conferences", force: :cascade do |t|
    t.string "title"
    t.text "description"
    t.date "start_date"
    t.date "end_date"
    t.date "submission_deadline"
    t.string "location"
    t.string "website_url"
    t.boolean "is_scopus", default: false
    t.boolean "is_elibrary", default: false
    t.integer "status", default: 1
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "creator_id"
    t.string "acronym"
    t.integer "icore_entry_id"
    t.datetime "icore_checked_at"
    t.index ["creator_id"], name: "index_conferences_on_creator_id"
    t.index ["icore_entry_id"], name: "index_conferences_on_icore_entry_id"
  end

  create_table "icore_entries", force: :cascade do |t|
    t.string "source", null: false
    t.string "title", null: false
    t.string "normalized_title", null: false
    t.string "acronym"
    t.string "acronym_key"
    t.string "rank", null: false
    t.integer "external_id"
    t.string "dblp_url"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["source", "acronym_key"], name: "index_icore_entries_on_source_and_acronym_key"
    t.index ["source", "normalized_title"], name: "index_icore_entries_on_source_and_normalized_title"
    t.index ["source", "title"], name: "index_icore_entries_on_source_and_title", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "bookmarks", "conferences"
  add_foreign_key "bookmarks", "users"
  add_foreign_key "conferences", "icore_entries"
  add_foreign_key "conferences", "users", column: "creator_id"
end
