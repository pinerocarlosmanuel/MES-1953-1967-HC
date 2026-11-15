class User < ApplicationRecord
  devise :database_authenticatable, :registerable, :recoverable, :rememberable, :validatable

  enum :role, { student: 0, teacher: 1, admin: 2 }

  has_many :events, dependent: :destroy
  has_many :routes, dependent: :destroy
  has_many :concept_maps, dependent: :destroy
  has_many :scores, dependent: :destroy
  has_many :study_cards, dependent: :destroy
  has_many :user_badges, dependent: :destroy
  has_many :badges, through: :user_badges
  has_many :user_challenges, dependent: :destroy

  validates :first_name, :last_name, :role, presence: true

  def display_name
    "#{first_name} #{last_name}"
  end

  def gamification
    @gamification ||= GamificationService.new(self)
  end
end
