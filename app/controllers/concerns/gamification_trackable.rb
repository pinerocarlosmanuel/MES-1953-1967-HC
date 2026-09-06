module GamificationTrackable
  extend ActiveSupport::Concern

  included do
    after_action :track_view, only: [ :show ], if: -> { user_signed_in? }
  end

  private

  def track_view
    resource = instance_variable_get(:"@#{controller_name.singularize}")
    return unless resource

    action = "#{controller_name.singularize}_view"
    current_user.gamification.award_points(action, source: resource)
  rescue ActiveRecord::RecordInvalid
  end
end
