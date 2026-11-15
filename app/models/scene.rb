class Scene < ApplicationRecord
  belongs_to :route
  has_one_attached :doc_clip
  has_one_attached :scene_video

  validates :chapter, :position, :title, :event_date, :region, :narrative, presence: true
  validates :position, numericality: { only_integer: true, greater_than: 0 }
  ENVIRONMENT_TYPES = %w[ciudad moncada sierra playa campamento fortaleza palacio bosque escuela plaza refugio internacional mar campo].freeze

  validates :environment_type, inclusion: { in: ENVIRONMENT_TYPES }

  scope :in_order, -> { order(position: :asc) }
end
