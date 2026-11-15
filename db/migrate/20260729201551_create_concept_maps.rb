class CreateConceptMaps < ActiveRecord::Migration[8.1]
  def change
    create_table :concept_maps do |t|
      t.string :title, null: false
      t.jsonb :nodes, null: false, default: []
      t.jsonb :edges, null: false, default: []
      t.references :user, null: false, foreign_key: true
      t.timestamps
    end
    add_index :concept_maps, :title
  end
end
