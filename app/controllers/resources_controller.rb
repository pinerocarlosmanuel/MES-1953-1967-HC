class ResourcesController < ApplicationController
  before_action :set_resourceable, only: %i[new create]
  before_action :set_resource, only: %i[show edit update destroy]
  before_action :authorize_resource!

  # EF-10/11: secciones de consulta y búsqueda leibles sin cuenta (H-01/H-03)
  skip_before_action :authenticate_user!, only: [ :index, :show ]

  def index
    @q = Resource.includes(:resourceable).ransack(params[:q])
    @q.sorts = "created_at desc" if @q.sorts.empty?
    @current_tema = params[:tema].to_i if Resource::TEMAS.key?(params[:tema].to_i)
    @resources = @q.result(distinct: true).by_tema(@current_tema).page(params[:page])
    @tema_counts = Resource.group(:tema).count
  end

  def show; end

  def new
    @resource = @resourceable ? @resourceable.resources.build : Resource.new
    @resource.tema = params[:tema].to_i if Resource::TEMAS.key?(params[:tema].to_i)
  end

  def create
    @resource = @resourceable ? @resourceable.resources.build(resource_params) : Resource.new(resource_params)
    if @resource.save
      redirect_to @resource, notice: "Recurso creado exitosamente."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @resource.update(resource_params)
      redirect_to @resource, notice: "Recurso actualizado."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @resource.destroy
    redirect_to resources_path, notice: "Recurso eliminado.", status: :see_other
  end

  private

  def set_resource
    @resource = Resource.find(params[:id])
  end

  def set_resourceable
    @resourceable = Event.find(params[:event_id]) if params[:event_id]
    @resourceable = Route.find(params[:route_id]) if params[:route_id]
    @resourceable = ConceptMap.find(params[:concept_map_id]) if params[:concept_map_id]
  end

  def authorize_resource!
    case action_name
    when "index", "show"
      authorize! :read, Resource
    when "destroy"
      authorize! :destroy, @resource
    when "edit", "update"
      authorize! :update, @resource
    else
      if @resourceable
        authorize! :create, @resourceable
      else
        authorize! :create, Resource
      end
    end
  end

  def resource_params
    params.require(:resource).permit(:name, :description, :category, :tema, :file, :resourceable_type, :resourceable_id)
  end
end
