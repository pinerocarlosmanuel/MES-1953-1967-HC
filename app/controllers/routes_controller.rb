class RoutesController < ApplicationController
  include GamificationTrackable
  before_action :authorize_route!, only: [ :new, :create, :edit, :update, :destroy ]
  # EF-10/11: secciones de consulta y búsqueda leibles sin cuenta (H-01/H-03)
  skip_before_action :authenticate_user!, only: [ :index, :show ]

  def index
    @q = Route.ransack(params[:q])
    @routes = @q.result.includes(:user).page(params[:page])
  end

  def show
    @route = Route.find(params[:id])
    @route_points = @route.route_points
  end

  def new
    @route = Route.new
    @route.route_points.build
  end

  def create
    @route = current_user.routes.build(route_params)
    if @route.save
      current_user.gamification.award_points("create_route", source: @route)
      redirect_to @route, notice: "Ruta creada exitosamente."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @route = Route.find(params[:id])
  end

  def update
    @route = Route.find(params[:id])
    if @route.update(route_params)
      redirect_to @route, notice: "Ruta actualizada exitosamente."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @route = Route.find(params[:id])
    @route.destroy
    redirect_to routes_path, notice: "Ruta eliminada."
  end

  private

  def authorize_route!
    case action_name
    when "create", "new"            then authorize! :create, Route
    when "destroy"                  then authorize! :destroy, Route.find(params[:id])
    else                            authorize! :update, Route.find(params[:id])
    end
  end

  def route_params
    params.require(:route).permit(:name, :description, :region, :geometria,
      route_points_attributes: [ :id, :name, :description, :latitude, :longitude, :position, :ar_content, :_destroy ])
  end
end
