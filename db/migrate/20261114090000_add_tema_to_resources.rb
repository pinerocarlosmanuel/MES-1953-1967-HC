class AddTemaToResources < ActiveRecord::Migration[8.1]
  def change
    add_column :resources, :tema, :integer
    add_index :resources, :tema
  end
end
