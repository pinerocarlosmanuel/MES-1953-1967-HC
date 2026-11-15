class EventsController < ApplicationController
  include GamificationTrackable

  before_action :authorize_event!, only: [ :new, :create, :edit, :update, :destroy ]

  # EF-10/11: secciones de consulta y búsqueda leibles sin cuenta (H-01/H-03)
  skip_before_action :authenticate_user!, only: [ :index, :show ]

  def index
    @q = Event.ransack(params[:q])
    @events = @q.result.includes(:user).order(event_date: :asc, id: :asc).page(params[:page]).per(50)
  end

  def show
    @event = Event.find(params[:id])
  end

  def new
    @event = Event.new
  end

  def create
    @event = current_user.events.build(event_params)
    if @event.save
      current_user.gamification.award_points("create_event", source: @event)
      redirect_to @event, notice: "Evento creado exitosamente."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @event = Event.find(params[:id])
  end

  def update
    @event = Event.find(params[:id])
    if @event.update(event_params)
      redirect_to @event, notice: "Evento actualizado exitosamente."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @event = Event.find(params[:id])
    @event.destroy
    redirect_to events_path, notice: "Evento eliminado."
  end

  private

  def authorize_event!
    case action_name
    when "create", "new"            then authorize! :create, Event
    when "destroy"                  then authorize! :destroy, Event.find(params[:id])
    else                            authorize! :update, Event.find(params[:id])
    end
  end

  def event_params
    params.require(:event).permit(:title, :description, :event_date, :event_date_end, :region, :event_type, :significance, :image)
  end
end
