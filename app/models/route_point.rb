class RoutePoint < ApplicationRecord
  belongs_to :route

  validates :name, :latitude, :longitude, :position, presence: true
  validate :marker_id_within_range

  def marker_id
    ar_content&.dig("marker_id")
  end

  def marker_id=(value)
    self.ar_content ||= {}
    if value.blank?
      ar_content.delete("marker_id")
    else
      ar_content["marker_id"] = value.to_i
    end
  end

  def zone_content
    zone_content_was || read_attribute(:zone_content)
  end

  def zone_type
    zone_type_was || read_attribute(:zone_type)
  end

  private

  def marker_id_within_range
    return if marker_id.nil?
    errors.add(:marker_id, "debe estar entre 0 y 7 (barcodes 3x3 de ARToolKit)") unless marker_id.between?(0, 7)
  end

  def self.ransackable_attributes(auth_object = nil)
    %w[name description latitude longitude position]
  end

  def self.ransackable_associations(auth_object = nil)
    %w[route]
  end
end
