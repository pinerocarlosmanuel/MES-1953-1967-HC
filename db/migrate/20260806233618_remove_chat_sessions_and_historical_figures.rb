class RemoveChatSessionsAndHistoricalFigures < ActiveRecord::Migration[8.1]
  def change
    drop_table :chat_sessions
    drop_table :historical_figures
  end
end
