class CreateScores < ActiveRecord::Migration[8.1]
  def change
    create_table :scores do |t|
      t.references :user, null: false, foreign_key: true
      t.integer :points, null: false, default: 0
      t.string :action_type, null: false
      t.string :source_type
      t.integer :source_id
      t.timestamps
    end
    add_index :scores, [ :user_id, :action_type ]
    add_index :scores, [ :source_type, :source_id ]
  end
end
