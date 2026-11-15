class CreateResources < ActiveRecord::Migration[8.1]
  def change
    create_table :resources do |t|
      t.references :resourceable, polymorphic: true, null: false, index: false
      t.string :name, null: false
      t.text :description
      t.timestamps
    end
    add_index :resources, [ :resourceable_type, :resourceable_id ], name: "idx_resources_on_resourceable"
  end
end
