class SearchController < ApplicationController
  # EF-10/11: secciones de consulta y búsqueda leibles sin cuenta (H-01/H-03)
  skip_before_action :authenticate_user!, only: [ :index ]

  def index
    @q = params[:q].to_s.strip
    return if @q.blank?

    like = "%#{@q}%"
    @events = Event.where("title ILIKE ? OR description ILIKE ? OR significance ILIKE ?", like, like, like).order(:event_date).limit(10)
    @routes = Route.where("name ILIKE ? OR description ILIKE ?", like, like).limit(10)
    @maps = ConceptMap.where("title ILIKE ?", like).limit(10)
    @resources = Resource.where("name ILIKE ? OR description ILIKE ?", like, like).limit(10)
    @total = @events.size + @routes.size + @maps.size + @resources.size
  end
end
