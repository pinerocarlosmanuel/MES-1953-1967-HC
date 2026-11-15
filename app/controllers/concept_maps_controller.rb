class ConceptMapsController < ApplicationController
  include GamificationTrackable
  before_action :authorize_concept_map!, only: [ :new, :create, :edit, :update, :destroy ]
  # EF-10/11: secciones de consulta y búsqueda leibles sin cuenta (H-01/H-03)
  skip_before_action :authenticate_user!, only: [ :index, :show ]

  def index
    @q = ConceptMap.ransack(params[:q])
    @concept_maps = @q.result.includes(:user).page(params[:page])
  end

  def show
    @concept_map = ConceptMap.find(params[:id])
  end

  def new
    @concept_map = ConceptMap.new
  end

  def create
    @concept_map = current_user.concept_maps.build(concept_map_params)
    if @concept_map.save
      current_user.gamification.award_points("create_concept_map", source: @concept_map)
      redirect_to @concept_map, notice: "Mapa conceptual creado exitosamente."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @concept_map = ConceptMap.find(params[:id])
  end

  def update
    @concept_map = ConceptMap.find(params[:id])
    if @concept_map.update(concept_map_params)
      redirect_to @concept_map, notice: "Mapa conceptual actualizado exitosamente."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @concept_map = ConceptMap.find(params[:id])
    @concept_map.destroy
    redirect_to concept_maps_path, notice: "Mapa conceptual eliminado."
  end

  private

  def authorize_concept_map!
    case action_name
    when "create", "new"            then authorize! :create, ConceptMap
    when "destroy"                  then authorize! :destroy, ConceptMap.find(params[:id])
    else                            authorize! :update, ConceptMap.find(params[:id])
    end
  end

  def concept_map_params
    raw = params.require(:concept_map).permit(:title, :nodes, :edges)
    raw[:nodes] = JSON.parse(raw[:nodes]) rescue [] if raw[:nodes].is_a?(String)
    raw[:edges] = JSON.parse(raw[:edges]) rescue [] if raw[:edges].is_a?(String)
    raw
  end
end
