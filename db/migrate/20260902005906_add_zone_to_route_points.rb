class AddZoneToRoutePoints < ActiveRecord::Migration[8.1]
  def change
    add_column :route_points, :zone_type, :string
    add_column :route_points, :zone_content, :text
  end
end
