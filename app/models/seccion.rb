class Seccion < ApplicationRecord
  self.table_name = "secciones"

  has_many :enlaces, dependent: :destroy

  validates :clave, presence: true, uniqueness: true
  validates :titulo, presence: true

  scope :publicas, -> { order(:orden, :clave) }

  def enlaces_ordenados
    enlaces.order(:orden, :titulo)
  end
end
