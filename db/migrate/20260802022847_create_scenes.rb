class CreateScenes < ActiveRecord::Migration[8.1]
  def change
    create_table :scenes do |t|
      t.references :route, null: false, foreign_key: true
      t.string :chapter, null: false
      t.integer :position, null: false
      t.string :title, null: false
      t.date :event_date, null: false
      t.string :region, null: false
      t.float :latitude
      t.float :longitude
      t.text :narrative, null: false
      t.string :environment_type, null: false, default: "sierra"
      t.jsonb :script, null: false, default: {}
      t.jsonb :questions, null: false, default: []

      t.timestamps
    end
    add_index :scenes, [ :route_id, :position ], unique: true
  end
end
