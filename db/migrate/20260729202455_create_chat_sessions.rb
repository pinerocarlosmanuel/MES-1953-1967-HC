class CreateChatSessions < ActiveRecord::Migration[8.1]
  def change
    create_table :chat_sessions do |t|
      t.references :user, null: false, foreign_key: true
      t.references :historical_figure, null: false, foreign_key: true
      t.jsonb :messages, null: false, default: []
      t.timestamps
    end
    add_index :chat_sessions, [ :user_id, :historical_figure_id ]
  end
end
