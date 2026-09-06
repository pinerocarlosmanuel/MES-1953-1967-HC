class RecorridosController < ApplicationController
  skip_before_action :authenticate_user!, only: [ :index, :show ]
  before_action :authenticate_user!, only: [ :complete ]

  def index
    @routes = Route.joins(:scenes).includes(:scenes).distinct.order(:name)
  end

  def show
    @route = Route.includes(:scenes).find(params[:id])
    @start_scene_id = params[:scene].to_i if params[:scene].present?
    render layout: "cinema"
  end

  def complete
    route = Route.find(params[:id])
    return head(:unprocessable_entity) unless current_user

    if current_user.scores.exists?(action_type: "complete_recorrido", source_type: "Route", source_id: route.id)
      return render json: { awarded: 0, total_points: GamificationService.new(current_user).total_points, message: "Ya completaste este recorrido antes. Repítelo para mejorar tus conocimientos." }
    end

    correct = params[:correct].to_i
    total = params[:total].to_i
    perfect = total > 0 && correct == total
    gam = GamificationService.new(current_user)

    correct.times { gam.award_points("complete_scene", source: route) }
    gam.award_points("scene_perfect", source: route) if perfect
    gam.award_points("complete_recorrido", source: route)

    render json: {
      awarded: (correct * 5) + (perfect ? 10 : 0) + 20,
      total_points: gam.total_points,
      perfect: perfect
    }
  end
end
