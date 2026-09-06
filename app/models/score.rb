class Score < ApplicationRecord
  belongs_to :user

  validates :points, :action_type, presence: true

  ACTION_POINTS = {
    "view_event" => 1,
    "create_event" => 5,
    "view_route" => 2,
    "create_route" => 10,
    "view_concept_map" => 2,
    "create_concept_map" => 8,
    "login_streak" => 5,
    "complete_challenge" => 15,
    "complete_scene" => 5,
    "open_question" => 5,
    "scene_perfect" => 10,
    "complete_recorrido" => 20
  }.freeze

  scope :by_user, ->(user) { where(user: user) }
  scope :today, -> { where(created_at: Time.current.beginning_of_day..Time.current.end_of_day) }

  def self.total_for(user)
    where(user: user).sum(:points)
  end

  def self.by_action(user, action)
    where(user: user, action_type: action)
  end

  ACTION_LABELS = {
    "view_event" => "Ver evento",
    "event_view" => "Ver evento",
    "create_event" => "Crear evento",
    "view_route" => "Ver ruta",
    "route_view" => "Ver ruta",
    "create_route" => "Crear ruta",
    "view_concept_map" => "Ver mapa conceptual",
    "concept_map_view" => "Ver mapa conceptual",
    "create_concept_map" => "Crear mapa conceptual",
    "login_streak" => "Racha de inicio de sesión",
    "complete_challenge" => "Completar desafío",
    "complete_scene" => "Completar escena",
    "open_question" => "Abrir pregunta",
    "scene_perfect" => "Escena perfecta",
    "complete_recorrido" => "Completar recorrido"
  }.freeze

  def self.action_label(action)
    ACTION_LABELS.fetch(action, action.humanize)
  end
end
