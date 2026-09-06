class CreateRoutePoints < ActiveRecord::Migration[8.1]
  def change
    create_table :route_points do |t|
      t.references :route, null: false, foreign_key: true
      t.string :name, null: false
      t.text :description
      t.decimal :latitude, precision: 10, scale: 7, null: false
      t.decimal :longitude, precision: 10, scale: 7, null: false
      t.integer :position, null: false, default: 0
      t.jsonb :ar_content
      t.timestamps
    end
    add_index :route_points, [ :route_id, :position ]
    add_index :route_points, [ :latitude, :longitude ]
  end
end
