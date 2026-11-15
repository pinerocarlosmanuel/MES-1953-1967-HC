class CreateRoutes < ActiveRecord::Migration[8.1]
  def change
    create_table :routes do |t|
      t.string :name, null: false
      t.text :description
      t.string :region, null: false
      t.jsonb :geometria
      t.references :user, null: false, foreign_key: true
      t.timestamps
    end
    add_index :routes, :region
    add_index :routes, :name
  end
end
