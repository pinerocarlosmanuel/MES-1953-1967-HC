class UserChallenge < ApplicationRecord
  belongs_to :user
  belongs_to :challenge

  validates :progress, presence: true

  def completed?
    completed_at.present?
  end

  def complete!
    update(progress: 100, completed_at: Time.current)
  end
end
