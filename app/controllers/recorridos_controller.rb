class RecorridosController < ApplicationController
  skip_before_action :authenticate_user!, only: [ :index, :show, :complete ]
  # EF-12: el cierre del recorrido admite invitado (la recompensa queda marcada
  # como sesión local dentro de la acción; H-02)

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
    correct = params[:correct].to_i
    total = params[:total].to_i
    perfect = total > 0 && correct == total

    return guest_complete(route, correct, perfect) unless current_user

    if current_user.scores.exists?(action_type: "complete_recorrido", source_type: "Route", source_id: route.id)
      return render json: { awarded: 0, total_points: GamificationService.new(current_user).total_points, message: "Ya completaste este recorrido antes. Repítelo para mejorar tus conocimientos." }
    end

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

  private

  # EF-12: cierre con puntos de sesión para invitado (H-02) — sin escritura en BD,
  # la recompensa se refleja localmente y con mensaje de sincronización diferida.
  def guest_complete(route, correct, perfect)
    awarded = (correct * 5) + (perfect ? 10 : 0) + 20
    points = session[:guest_points].to_i + awarded
    session[:guest_points] = points
    render json: {
      awarded: awarded,
      total_points: points,
      local: true,
      perfect: perfect,
      message: "Puntos de esta sesión. Inicia sesión para guardarlos en tu cuenta."
    }
  end
end
