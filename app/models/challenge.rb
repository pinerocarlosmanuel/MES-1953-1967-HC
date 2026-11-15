class Challenge < ApplicationRecord
  has_many :user_challenges, dependent: :destroy

  validates :name, :reward_points, presence: true

  scope :active, -> { where(active: true).where("(starts_at IS NULL OR starts_at <= ?) AND (ends_at IS NULL OR ends_at >= ?)", Time.current, Time.current) }

  def self.ransackable_attributes(auth_object = nil)
    %w[name description reward_points]
  end
end
