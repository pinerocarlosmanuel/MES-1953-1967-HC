class CreateChallenges < ActiveRecord::Migration[8.1]
  def change
    create_table :challenges do |t|
      t.string :name, null: false
      t.text :description
      t.integer :reward_points, null: false, default: 10
      t.datetime :starts_at
      t.datetime :ends_at
      t.boolean :active, null: false, default: true
      t.timestamps
    end
    add_index :challenges, :active
  end
end
