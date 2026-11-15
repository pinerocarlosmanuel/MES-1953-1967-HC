class CreateStudyCards < ActiveRecord::Migration[8.0]
  def change
    create_table :study_cards do |t|
      t.references :user, null: false, foreign_key: true
      t.references :scene, null: false, foreign_key: true
      t.string :state, default: "nueva", null: false
      t.float :due, null: false
      t.float :stability, default: 0.0, null: false
      t.float :difficulty, default: 0.0, null: false
      t.integer :reps, default: 0, null: false
      t.integer :lapses, default: 0, null: false
      t.timestamps
    end
    add_index :study_cards, [ :user_id, :scene_id ], unique: true
  end
end
