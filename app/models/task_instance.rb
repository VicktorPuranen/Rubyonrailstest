class TaskInstance < ApplicationRecord
  # Связь с шаблоном задачи
  belongs_to :task

  # Валидации, чтобы данные всегда были корректными
  validates :occurrence_date, presence: true
  validates :status, inclusion: { in: %w[pending completed cancelled] }
  
  # Метод-помощник, чтобы проверить, является ли экземпляр "отрывом" от правила
  def overridden?
    overridden_title.present? || overridden_description.present? || rescheduled_at.present?
  end
end