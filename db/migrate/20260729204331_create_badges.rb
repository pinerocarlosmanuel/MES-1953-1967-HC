class CreateBadges < ActiveRecord::Migration[8.1]
  def change
    create_table :badges do |t|
      t.string :name, null: false
      t.text :description
      t.string :icon
      t.jsonb :criteria, null: false, default: {}
      t.timestamps
    end
    add_index :badges, :name, unique: true
  end
end
