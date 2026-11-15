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

ActiveRecord::Schema[8.1].define(version: 2026_11_14_090000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"
  enable_extension "postgis"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "badges", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.jsonb "criteria", default: {}, null: false
    t.text "description"
    t.string "icon"
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_badges_on_name", unique: true
  end

  create_table "challenges", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.text "description"
    t.datetime "ends_at"
    t.string "name", null: false
    t.integer "reward_points", default: 10, null: false
    t.datetime "starts_at"
    t.datetime "updated_at", null: false
    t.index ["active"], name: "index_challenges_on_active"
  end

  create_table "concept_maps", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.jsonb "edges", default: [], null: false
    t.jsonb "nodes", default: [], null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["title"], name: "index_concept_maps_on_title"
    t.index ["user_id"], name: "index_concept_maps_on_user_id"
  end

  create_table "configuraciones", force: :cascade do |t|
    t.string "clave", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.jsonb "valor", default: {}, null: false
    t.index ["clave"], name: "index_configuraciones_on_clave", unique: true
  end

  create_table "enlaces", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "descripcion"
    t.integer "orden", default: 0, null: false
    t.bigint "seccion_id", null: false
    t.string "titulo", null: false
    t.datetime "updated_at", null: false
    t.string "url", null: false
    t.index ["seccion_id"], name: "index_enlaces_on_seccion_id"
  end

  create_table "events", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.date "event_date", null: false
    t.date "event_date_end"
    t.string "event_type", null: false
    t.string "image"
    t.string "region", null: false
    t.string "significance"
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["event_date"], name: "index_events_on_event_date"
    t.index ["event_type"], name: "index_events_on_event_type"
    t.index ["region", "event_date"], name: "index_events_on_region_and_event_date"
    t.index ["region"], name: "index_events_on_region"
    t.index ["user_id"], name: "index_events_on_user_id"
  end

  create_table "resources", force: :cascade do |t|
    t.string "category"
    t.datetime "created_at", null: false
    t.text "description"
    t.string "name", null: false
    t.bigint "resourceable_id"
    t.string "resourceable_type"
    t.integer "tema"
    t.datetime "updated_at", null: false
    t.index ["resourceable_type", "resourceable_id"], name: "idx_resources_on_resourceable"
    t.index ["tema"], name: "index_resources_on_tema"
  end

  create_table "route_points", force: :cascade do |t|
    t.jsonb "ar_content"
    t.datetime "created_at", null: false
    t.text "description"
    t.decimal "latitude", precision: 10, scale: 7, null: false
    t.decimal "longitude", precision: 10, scale: 7, null: false
    t.string "name", null: false
    t.integer "position", default: 0, null: false
    t.bigint "route_id", null: false
    t.datetime "updated_at", null: false
    t.text "zone_content"
    t.string "zone_type"
    t.index ["latitude", "longitude"], name: "index_route_points_on_latitude_and_longitude"
    t.index ["route_id", "position"], name: "index_route_points_on_route_id_and_position"
    t.index ["route_id"], name: "index_route_points_on_route_id"
  end

  create_table "routes", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.jsonb "geometria"
    t.string "name", null: false
    t.string "region", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["name"], name: "index_routes_on_name"
    t.index ["region"], name: "index_routes_on_region"
    t.index ["user_id"], name: "index_routes_on_user_id"
  end

  create_table "scenes", force: :cascade do |t|
    t.string "chapter"
    t.datetime "created_at", null: false
    t.string "environment_type"
    t.date "event_date"
    t.float "latitude"
    t.float "longitude"
    t.text "narrative"
    t.string "objetivo"
    t.integer "position"
    t.jsonb "pregunta_abierta", default: {}
    t.jsonb "questions"
    t.string "region"
    t.bigint "route_id", null: false
    t.jsonb "script"
    t.string "title"
    t.datetime "updated_at", null: false
    t.index ["route_id"], name: "index_scenes_on_route_id"
  end

  create_table "scores", force: :cascade do |t|
    t.string "action_type", null: false
    t.datetime "created_at", null: false
    t.integer "points", default: 0, null: false
    t.integer "source_id"
    t.string "source_type"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["source_type", "source_id"], name: "index_scores_on_source_type_and_source_id"
    t.index ["user_id", "action_type"], name: "index_scores_on_user_id_and_action_type"
    t.index ["user_id"], name: "index_scores_on_user_id"
  end

  create_table "secciones", force: :cascade do |t|
    t.string "clave", null: false
    t.datetime "created_at", null: false
    t.text "cuerpo"
    t.integer "orden", default: 0, null: false
    t.string "subtitulo"
    t.string "titulo", null: false
    t.datetime "updated_at", null: false
    t.index ["clave"], name: "index_secciones_on_clave", unique: true
  end

  create_table "study_cards", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.float "difficulty", default: 0.0, null: false
    t.float "due", null: false
    t.integer "lapses", default: 0, null: false
    t.integer "reps", default: 0, null: false
    t.bigint "scene_id", null: false
    t.float "stability", default: 0.0, null: false
    t.string "state", default: "nueva", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["scene_id"], name: "index_study_cards_on_scene_id"
    t.index ["user_id", "scene_id"], name: "index_study_cards_on_user_id_and_scene_id", unique: true
    t.index ["user_id"], name: "index_study_cards_on_user_id"
  end

  create_table "user_badges", force: :cascade do |t|
    t.bigint "badge_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["badge_id"], name: "index_user_badges_on_badge_id"
    t.index ["user_id", "badge_id"], name: "index_user_badges_on_user_id_and_badge_id", unique: true
    t.index ["user_id"], name: "index_user_badges_on_user_id"
  end

  create_table "user_challenges", force: :cascade do |t|
    t.bigint "challenge_id", null: false
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.integer "progress", default: 0, null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["challenge_id"], name: "index_user_challenges_on_challenge_id"
    t.index ["user_id", "challenge_id"], name: "index_user_challenges_on_user_id_and_challenge_id", unique: true
    t.index ["user_id"], name: "index_user_challenges_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "first_name"
    t.string "last_name"
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.integer "role"
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "concept_maps", "users"
  add_foreign_key "enlaces", "secciones"
  add_foreign_key "events", "users"
  add_foreign_key "route_points", "routes"
  add_foreign_key "routes", "users"
  add_foreign_key "scenes", "routes"
  add_foreign_key "scores", "users"
  add_foreign_key "study_cards", "scenes"
  add_foreign_key "study_cards", "users"
  add_foreign_key "user_badges", "badges"
  add_foreign_key "user_badges", "users"
  add_foreign_key "user_challenges", "challenges"
  add_foreign_key "user_challenges", "users"
end
