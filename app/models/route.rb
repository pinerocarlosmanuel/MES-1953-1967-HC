class Route < ApplicationRecord
  belongs_to :user
  has_many :route_points, -> { order(position: :asc) }, dependent: :destroy
  has_many :scenes, -> { in_order }, dependent: :destroy
  has_many :resources, as: :resourceable, dependent: :destroy

  validates :name, :region, presence: true

  REGIONS = %w[Occidental Central Oriental].freeze
  validates :region, inclusion: { in: REGIONS }

  scope :by_region, ->(region) { where(region: region) if region.present? }

  def self.ransackable_attributes(auth_object = nil)
    %w[name description region]
  end

  def self.ransackable_associations(auth_object = nil)
    %w[route_points user resources]
  end
end
