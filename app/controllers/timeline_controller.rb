class TimelineController < ApplicationController
  GROUP_COLORS = %w[#d62728 #1f77b4 #2ca02c #ff7f0e #e377c2 #17becf #9467bd #8c564b #bcbd22 #7f7f7f #aec7e8 #98df8a #c5b0d5].freeze

  # EF-10/11: secciones de consulta y búsqueda leibles sin cuenta (H-01/H-03)
  skip_before_action :authenticate_user!, only: [ :index ]

  def index
    @region = params[:region].presence
    @type = params[:type].presence
    @year = params[:year].presence

    @events = Event.order(:event_date)
    @events = @events.by_region(@region) if @region.present?
    @events = @events.by_type(@type) if @type.present?
    if @year.present?
      y = @year.to_i
      @events = @events.where(event_date: Date.new(y, 1, 1)..Date.new(y, 12, 31))
    end

    @years = Event.pluck(Arel.sql("DISTINCT EXTRACT(YEAR FROM event_date)")).compact.map(&:to_i).sort
    @groups = @events.pluck(:event_type).uniq.sort
    @timeline_json = @events.map do |e|
      {
        id: e.id,
        content: e.title,
        start: e.event_date.iso8601,
        group: e.event_type,
        title: e.significance.presence || e.title
      }
    end.to_json
    @groups_json = @groups.map.with_index do |type, i|
      { id: type, content: type.humanize, style: "background-color: #{GROUP_COLORS[i % GROUP_COLORS.size]}; color: white;" }
    end.to_json
    @timeline_json = @timeline_json.gsub("</", "<\\/")
    @groups_json = @groups_json.gsub("</", "<\\/")
  end
end
