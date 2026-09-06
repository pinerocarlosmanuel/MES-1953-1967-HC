class CreateEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :events do |t|
      t.string :title, null: false
      t.text :description
      t.date :event_date, null: false
      t.date :event_date_end
      t.string :region, null: false
      t.string :event_type, null: false
      t.string :significance
      t.references :user, null: false, foreign_key: true
      t.timestamps
    end
    add_index :events, :region
    add_index :events, :event_date
    add_index :events, :event_type
    add_index :events, [ :region, :event_date ]
  end
end
