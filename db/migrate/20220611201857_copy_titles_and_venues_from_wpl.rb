class CopyTitlesAndVenuesFromWpl < ActiveRecord::Migration[7.0]
  def change
    create_table "venues", force: :cascade do |t|
      t.string "name", null: false
      # for the venues unique URL
      t.string "slug", null: false
      t.datetime "created_at", null: false
      t.datetime "updated_at", null: false
    end

    create_table "titles", force: :cascade do |t|
      t.string "name", null: false
      t.string "acronym"
      t.datetime "created_at", null: false
      t.datetime "updated_at", null: false
      t.string "manufacturer_name"
    end
  end
end
