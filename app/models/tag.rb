class Tag < ApplicationRecord
  # Связь многие-ко-многим с задачами
  has_and_belongs_to_many :tasks

  validates :name, presence: true, uniqueness: true

  # Колбэки для защиты системных тегов
  before_destroy :protect_system_tags
  before_update :protect_system_tags

  private

  def protect_system_tags
    if system? || %w[отчетность операции звонок].include?(name_was)
      errors.add(:base, "Запрещено изменять или удалять системные теги")
      throw :abort # Прерывает операцию удаления/обновления в Rails
    end
  end
end