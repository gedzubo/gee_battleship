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

ActiveRecord::Schema[8.1].define(version: 2027_01_01_110000) do
  create_table "invitations", force: :cascade do |t|
    t.integer "inviter_id", null: false
    t.integer "invitee_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["invitee_id"], name: "index_invitations_on_invitee_id"
    t.index ["inviter_id", "invitee_id"], name: "index_invitations_on_inviter_id_and_invitee_id", unique: true
  end

  create_table "live_connections", id: :string, force: :cascade do |t|
    t.integer "session_id", null: false
    t.datetime "expires_at", null: false
    t.index ["expires_at"], name: "index_live_connections_on_expires_at"
    t.index ["session_id"], name: "index_live_connections_on_session_id"
  end

  create_table "matches", force: :cascade do |t|
    t.datetime "finished_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "ended_by"
  end

  create_table "players", force: :cascade do |t|
    t.integer "match_id", null: false
    t.integer "user_id", null: false
    t.string "result"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "ready_at"
    t.boolean "shoots_first", default: false, null: false
    t.index ["match_id", "user_id"], name: "index_players_on_match_id_and_user_id", unique: true
    t.index ["match_id"], name: "index_players_on_one_first_shooter_per_match", unique: true, where: "shoots_first"
    t.index ["user_id"], name: "index_players_on_one_open_match_per_user", unique: true, where: "result IS NULL"
    t.index ["user_id"], name: "index_players_on_user_id"
  end

  create_table "sessions", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "ships", force: :cascade do |t|
    t.integer "player_id", null: false
    t.string "type", null: false
    t.integer "row", null: false
    t.integer "column", null: false
    t.string "direction", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["player_id", "type"], name: "index_ships_on_player_id_and_type", unique: true
    t.check_constraint "\"row\" BETWEEN 1 AND 10 AND \"column\" BETWEEN 1 AND 10", name: "ships_position"
    t.check_constraint "direction IN ('horizontal', 'vertical')", name: "ships_direction"
    t.check_constraint "type IN ('carrier', 'battleship', 'cruiser', 'submarine', 'destroyer')", name: "ships_type"
  end

  create_table "shots", force: :cascade do |t|
    t.integer "match_id", null: false
    t.integer "player_id", null: false
    t.integer "number", null: false
    t.integer "row", null: false
    t.integer "column", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["match_id", "number"], name: "index_shots_on_match_id_and_number", unique: true
    t.index ["player_id", "row", "column"], name: "index_shots_on_player_id_and_row_and_column", unique: true
    t.check_constraint "\"row\" BETWEEN 1 AND 10 AND \"column\" BETWEEN 1 AND 10", name: "shots_position"
  end

  create_table "users", force: :cascade do |t|
    t.string "username", null: false, collation: "NOCASE"
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["username"], name: "index_users_on_username", unique: true
  end

  add_foreign_key "invitations", "users", column: "invitee_id"
  add_foreign_key "invitations", "users", column: "inviter_id"
  add_foreign_key "live_connections", "sessions"
  add_foreign_key "players", "matches"
  add_foreign_key "players", "users"
  add_foreign_key "sessions", "users"
  add_foreign_key "ships", "players"
  add_foreign_key "shots", "matches"
  add_foreign_key "shots", "players"
end
