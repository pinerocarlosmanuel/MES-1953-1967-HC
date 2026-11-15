class Event < ApplicationRecord
  belongs_to :user
  has_many :resources, as: :resourceable, dependent: :destroy

  after_create_commit -> { broadcast_prepend_later_to "events" }
  after_update_commit -> { broadcast_replace_later_to "events" }
  after_destroy_commit -> { broadcast_remove_to "events" }

  validates :title, :event_date, :region, :event_type, presence: true

  REGIONS = %w[Occidental Central Oriental Internacional Nacional].freeze
  TYPES = %w[action evento organizacion documento batalla discurso otro combate campana ley crisis ataque declaracion sancion].freeze

  validates :region, inclusion: { in: REGIONS }
  validates :event_type, inclusion: { in: TYPES }

  scope :by_region, ->(region) { where(region: region) if region.present? }
  scope :by_type, ->(type) { where(event_type: type) if type.present? }
  scope :by_date_range, ->(start_date, end_date) {
    where(event_date: start_date..end_date) if start_date.present? && end_date.present?
  }

  def self.ransackable_attributes(auth_object = nil)
    %w[title description region event_type event_date significance]
  end

  def self.ransackable_associations(auth_object = nil)
    %w[user resources]
  end
end
