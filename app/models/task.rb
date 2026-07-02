class Task < ApplicationRecord
  has_many :task_tags, dependent: :destroy
  has_many :tags, through: :task_tags
  has_many :task_instances, dependent: :destroy
  before_validation :set_default_status, on: :create
  validates :title, :status, :start_date, :recurrence_type, presence: true
  validates :recurrence_type, inclusion: { in: %w[single daily monthly specific_dates even_odd] }
  validates :even_odd_type, inclusion: { in: %w[even odd] }, allow_nil: true

  # Главный метод бизнес-логики: выпадает ли задача на указанную дату?
  def matches_date?(date)
    # Если дата раньше старта или позже окончания (если оно задано) — сразу мимо
    return false if date < start_date
    return false if end_date.present? && date > end_date

    case recurrence_type
    when 'daily'
      # Каждые N дней
      (date - start_date).to_i % (recurrence_interval || 1) == 0

    when 'weekly'
      # Должен совпадать день недели (например, строго по средам) 
      # и соблюдаться интервал в N недель
      return false unless date.wday == start_date.wday
      weeks_between = (date - start_date).to_i / 7
      weeks_between % (recurrence_interval || 1) == 0

    when 'monthly'
      # Должно совпадать число месяца (e.g. каждое 5-е число)
      # и соблюдаться интервал в N месяцев
      return false unless date.day == start_date.day
      months_between = (date.year - start_date.year) * 12 + (date.month - start_date.month)
      months_between % (recurrence_interval || 1) == 0

    when 'even_odd'
      # Графики: по чётным или нечётным числам месяца
      if even_odd_type == 'even'
        date.day.even?
      elsif even_odd_type == 'odd'
        date.day.odd?
      else
        false
      end

    else
      # Если recurrence_type nil или пустой — это одиночная задача строго в день старта
      date == start_date
    end
  end
  private

  def set_default_status
    self.status ||= 'pending'
  end
end