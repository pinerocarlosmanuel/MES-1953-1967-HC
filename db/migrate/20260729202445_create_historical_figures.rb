class CreateHistoricalFigures < ActiveRecord::Migration[8.1]
  def change
    create_table :historical_figures do |t|
      t.string :name, null: false
      t.string :title
      t.text :biography
      t.text :system_prompt, null: false
      t.string :provider, null: false, default: "ollama"
      t.string :model_identifier, null: false, default: "llama3"
      t.string :avatar_url
      t.integer :era_start
      t.integer :era_end
      t.boolean :active, null: false, default: true
      t.timestamps
    end
    add_index :historical_figures, :active
    add_index :historical_figures, :name, unique: true
  end
end
