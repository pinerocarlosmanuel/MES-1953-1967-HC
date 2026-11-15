class ArSessionsController < ApplicationController
  # EF-10/11: secciones de consulta y búsqueda leibles sin cuenta (H-01/H-03)
  skip_before_action :authenticate_user!, only: [ :index, :show ]

  def index
    @routes = Route.includes(:route_points).all
    @ar_routes = @routes.select { |r| r.route_points.any? { |p| p.ar_content.present? } }
    @routes_without_ar = @routes.reject { |r| r.route_points.any? { |p| p.ar_content.present? } }
  end

  def show
    @route = Route.find(params[:id])
    @route_points = @route.route_points.select { |p| p.ar_content.present? && (p.ar_content["marker_id"].present? || p.ar_content["pattern"].present?) }
  end

  def gps
    @route = Route.find(params[:id])
    @route_points = @route.route_points.select { |p| p.latitude.present? && p.longitude.present? }
  end

  def markers_print
    @routes = Route.includes(:route_points).all
    @markers = @routes.flat_map do |route|
      route.route_points.select { |p| p.ar_content.present? }.map do |point|
        {
          type: point.ar_content["pattern"].present? ? "pattern" : "barcode",
          pattern: point.ar_content["pattern"],
          marker_id: point.ar_content["marker_id"],
          name: point.name,
          description: point.description,
          route_name: route.name
        }
      end
    end
  end
end
