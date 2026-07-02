# app/services/task_calendar_service.rb
class TaskCalendarService
  def initialize(start_date:, end_date:, status: nil)
    @start_date = Date.parse(start_date.to_s)
    @end_date = Date.parse(end_date.to_s)
    @status = status
  end

  def call
    # 1. Извлекаем шаблоны задач
    tasks = Task.includes(:tags)
                .where("start_date <= ?", @end_date)
                .where("end_date IS NULL OR end_date >= ?", @start_date)

    # 2. Вытягиваем маски исключений
    instances = TaskInstance.where(occurrence_date: @start_date..@end_date)
                            .index_by { |ti| [ti.task_id, ti.occurrence_date] }

    calendar = []

    # 3. Собираем сетку по дням
    (@start_date..@end_date).each do |date|
      tasks.each do |task|
        next unless task.matches_date?(date)

        instance = instances[[task.id, date]]

        # НОВОЕ: Если этот день был отменен, мы просто пропускаем его и не добавляем в сетку
        next if instance&.status == 'cancelled'

        task_data = build_task_data(task, date, instance)

        if @status.present?
          next if task_data[:status] != @status
        end

        calendar << task_data
      end
    end

    calendar.sort_by { |t| t[:occurrence_date] }
  end

  private

  def build_task_data(task, date, instance)
    {
      task_id: task.id,
      occurrence_date: date,
      title: instance&.overridden_title.present? ? instance.overridden_title : task.title,
      description: instance&.overridden_description.present? ? instance.overridden_description : task.description,
      status: instance ? instance.status : 'pending', 
      rescheduled_at: instance&.rescheduled_at,
      is_exception: instance.present?, 
      tags: task.tags.as_json(only: [:id, :name])
    }
  end
end