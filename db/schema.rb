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

ActiveRecord::Schema[7.0].define(version: 2022_09_04_184058) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "engagements", force: :cascade do |t|
    t.string "engageable_type", null: false
    t.bigint "engageable_id", null: false
    t.bigint "user_id", null: false
    t.string "kind", default: "vouch", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["engageable_type", "engageable_id"], name: "index_engagements_on_engageable"
    t.index ["user_id"], name: "index_engagements_on_user_id"
  end

  create_table "profiles", force: :cascade do |t|
    t.string "initials"
    t.string "first_name"
    t.string "last_name"
    t.bigint "user_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "username"
    t.integer "zipcode"
    t.index ["user_id"], name: "index_profiles_on_user_id"
  end

  create_table "residencies", force: :cascade do |t|
    t.bigint "title_id", null: false
    t.bigint "venue_id", null: false
    t.boolean "is_current", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["title_id"], name: "index_residencies_on_title_id"
    t.index ["venue_id"], name: "index_residencies_on_venue_id"
  end

  create_table "scores", force: :cascade do |t|
    t.integer "value"
    t.boolean "is_approved", default: false, null: false
    t.bigint "profile_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "venue_id"
    t.bigint "title_id"
    t.bigint "velma_id"
    t.string "initials"
    t.boolean "is_selected", default: false, null: false
    t.boolean "is_processed", default: false, null: false
    t.boolean "is_elevated", default: false, null: false
    t.boolean "is_ignored", default: false, null: false
    t.string "long_name"
    t.boolean "is_ignorable", default: false, null: false
    t.boolean "is_claim_attempted", default: false, null: false
    t.bigint "selfie_id"
    t.index ["profile_id"], name: "index_scores_on_profile_id"
    t.index ["selfie_id"], name: "index_scores_on_selfie_id"
    t.index ["title_id"], name: "index_scores_on_title_id"
    t.index ["velma_id"], name: "index_scores_on_velma_id"
    t.index ["venue_id"], name: "index_scores_on_venue_id"
  end

  create_table "selfies", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "is_submitted", default: false, null: false
    t.index ["user_id"], name: "index_selfies_on_user_id"
  end

  create_table "titles", force: :cascade do |t|
    t.string "name", null: false
    t.string "acronym"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "manufacturer_name"
    t.boolean "is_long_name", default: false, null: false
    t.string "color", default: "#CD0A6D", null: false
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.string "confirmation_token"
    t.datetime "confirmed_at"
    t.datetime "confirmation_sent_at"
    t.string "unconfirmed_email"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "is_admin", default: false, null: false
    t.index ["confirmation_token"], name: "index_users_on_confirmation_token", unique: true
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  create_table "velmas", force: :cascade do |t|
    t.string "mac"
    t.bigint "user_id"
    t.bigint "title_id"
    t.bigint "venue_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["mac"], name: "index_velmas_on_mac"
    t.index ["title_id"], name: "index_velmas_on_title_id"
    t.index ["user_id"], name: "index_velmas_on_user_id"
    t.index ["venue_id"], name: "index_velmas_on_venue_id"
  end

  create_table "venues", force: :cascade do |t|
    t.string "name", null: false
    t.string "slug", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.jsonb "metadata"
    t.string "postal_code"
    t.string "street_address"
    t.string "city"
    t.string "state"
    t.string "phone"
    t.string "website"
    t.string "hours_of_operation"
    t.boolean "is_active", default: false, null: false
    t.bigint "submitter_id"
    t.index ["submitter_id"], name: "index_venues_on_submitter_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "engagements", "users"
  add_foreign_key "residencies", "titles"
  add_foreign_key "residencies", "venues"
  add_foreign_key "scores", "velmas"
  add_foreign_key "selfies", "users"
  add_foreign_key "velmas", "titles"
  add_foreign_key "velmas", "users"
  add_foreign_key "velmas", "venues"
  add_foreign_key "venues", "users", column: "submitter_id"
end
