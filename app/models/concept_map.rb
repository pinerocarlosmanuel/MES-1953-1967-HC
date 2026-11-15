class ConceptMap < ApplicationRecord
  belongs_to :user
  has_many :resources, as: :resourceable, dependent: :destroy

  validates :title, presence: true

  def self.ransackable_attributes(auth_object = nil)
    %w[title]
  end

  def self.ransackable_associations(auth_object = nil)
    %w[user resources]
  end
end
