class StudyCard < ApplicationRecord
  belongs_to :user
  belongs_to :scene

  scope :due, -> { where("due <= ?", Time.current.to_f) }
  scope :for_scene, ->(scene) { where(scene: scene) }

  def fsrs
    @fsrs ||= FsrsService.new(self)
  end
end
