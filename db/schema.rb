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

ActiveRecord::Schema[8.0].define(version: 2025_12_23_023713) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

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

  create_table "league_members", force: :cascade do |t|
    t.bigint "league_id", null: false
    t.bigint "user_id", null: false
    t.datetime "joined_at", null: false
    t.integer "status", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "league_points", default: 0, null: false
    t.index ["league_id", "user_id"], name: "index_league_members_on_league_id_and_user_id", unique: true
    t.index ["league_id"], name: "index_league_members_on_league_id"
    t.index ["user_id"], name: "index_league_members_on_user_id"
  end

  create_table "leagues", force: :cascade do |t|
    t.string "name", null: false
    t.text "description"
    t.bigint "admin_id", null: false
    t.integer "privacy", default: 0, null: false
    t.integer "max_participants"
    t.jsonb "points_config", default: {"1"=>10, "2"=>7, "3"=>5, "4"=>3, "5"=>1}
    t.string "invite_code"
    t.boolean "allow_late_submissions", default: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["admin_id"], name: "index_leagues_on_admin_id"
    t.index ["invite_code"], name: "index_leagues_on_invite_code", unique: true
    t.index ["privacy"], name: "index_leagues_on_privacy"
  end

  create_table "point_awards", force: :cascade do |t|
    t.bigint "league_member_id", null: false
    t.bigint "round_id", null: false
    t.integer "points", null: false
    t.integer "placement", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["league_member_id", "round_id"], name: "index_point_awards_on_league_member_id_and_round_id", unique: true
    t.index ["league_member_id"], name: "index_point_awards_on_league_member_id"
    t.index ["round_id"], name: "index_point_awards_on_round_id"
  end

  create_table "rounds", force: :cascade do |t|
    t.bigint "league_id", null: false
    t.integer "round_number", null: false
    t.string "theme", null: false
    t.text "theme_description"
    t.datetime "submission_start", null: false
    t.datetime "submission_end", null: false
    t.datetime "voting_start", null: false
    t.datetime "voting_end", null: false
    t.integer "status", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "league_points_awarded", default: false, null: false
    t.index ["league_id", "round_number"], name: "index_rounds_on_league_id_and_round_number", unique: true
    t.index ["league_id"], name: "index_rounds_on_league_id"
    t.index ["status"], name: "index_rounds_on_status"
  end

  create_table "submissions", force: :cascade do |t|
    t.bigint "round_id", null: false
    t.bigint "user_id", null: false
    t.string "song_url"
    t.integer "source_type", null: false
    t.string "title", null: false
    t.string "artist", null: false
    t.string "album"
    t.string "album_art_url"
    t.text "personal_note"
    t.datetime "submitted_at", null: false
    t.jsonb "metadata", default: {}
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["round_id", "user_id"], name: "index_submissions_on_round_id_and_user_id", unique: true
    t.index ["round_id"], name: "index_submissions_on_round_id"
    t.index ["source_type"], name: "index_submissions_on_source_type"
    t.index ["user_id"], name: "index_submissions_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", null: false
    t.string "password_digest", null: false
    t.string "display_name", null: false
    t.datetime "verified_at"
    t.string "verification_token"
    t.string "password_reset_token"
    t.datetime "password_reset_sent_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["password_reset_token"], name: "index_users_on_password_reset_token", unique: true
    t.index ["verification_token"], name: "index_users_on_verification_token", unique: true
  end

  create_table "vote_details", force: :cascade do |t|
    t.bigint "vote_id", null: false
    t.bigint "submission_id", null: false
    t.integer "points"
    t.integer "rank"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["submission_id"], name: "index_vote_details_on_submission_id"
    t.index ["vote_id", "submission_id"], name: "index_vote_details_on_vote_id_and_submission_id", unique: true
    t.index ["vote_id"], name: "index_vote_details_on_vote_id"
  end

  create_table "votes", force: :cascade do |t|
    t.bigint "round_id", null: false
    t.bigint "user_id", null: false
    t.datetime "submitted_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["round_id", "user_id"], name: "index_votes_on_round_id_and_user_id", unique: true
    t.index ["round_id"], name: "index_votes_on_round_id"
    t.index ["user_id"], name: "index_votes_on_user_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "league_members", "leagues"
  add_foreign_key "league_members", "users"
  add_foreign_key "leagues", "users", column: "admin_id"
  add_foreign_key "point_awards", "league_members"
  add_foreign_key "point_awards", "rounds"
  add_foreign_key "rounds", "leagues"
  add_foreign_key "submissions", "rounds"
  add_foreign_key "submissions", "users"
  add_foreign_key "vote_details", "submissions"
  add_foreign_key "vote_details", "votes"
  add_foreign_key "votes", "rounds"
  add_foreign_key "votes", "users"
end
