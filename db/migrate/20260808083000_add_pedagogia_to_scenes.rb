class AddPedagogiaToScenes < ActiveRecord::Migration[8.0]
  def change
    add_column :scenes, :objetivo, :string
    add_column :scenes, :pregunta_abierta, :jsonb, default: {}
  end
end
