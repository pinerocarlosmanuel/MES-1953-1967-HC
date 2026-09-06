class GamificationController < ApplicationController
  def show
    @gamification = current_user.gamification
    @total_points = @gamification.total_points
    @level = @gamification.level
    @points_to_next = @gamification.points_to_next_level
    @badges = @gamification.badges
    @active_challenges = @gamification.active_challenges
    @recent_scores = current_user.scores.order(created_at: :desc).limit(20)
    @due_cards = current_user.study_cards.due.order(:due).includes(:scene).first(10)
    @total_cards = current_user.study_cards.count
  end
end
