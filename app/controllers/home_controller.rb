class HomeController < ApplicationController
  skip_before_action :authenticate_user!, only: [ :index, :acerca ]

  def acerca; end

  def index
    @events_count = Event.count
    @routes_count = Route.count
    @concept_maps_count = ConceptMap.count
    @recorridos_count = Scene.select(:route_id).distinct.count
    @ar_routes_count = Route.joins(:route_points).where.not(route_points: { ar_content: nil }).distinct.count
    @cinema_count = Scene.count
  end
end
