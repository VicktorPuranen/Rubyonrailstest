class AddRecurrenceToTasks < ActiveRecord::Migration[8.0]
  def change
    # Проверяем наличие колонок, чтобы не вылетала ошибка при повторном запуске
    unless column_exists?(:tasks, :recurrence_type)
      add_column :tasks, :recurrence_type, :string, default: 'single'
    end

    unless column_exists?(:tasks, :recurrence_interval)
      add_column :tasks, :recurrence_interval, :integer, default: 1
    end

    unless column_exists?(:tasks, :even_odd_type)
      add_column :tasks, :even_odd_type, :string
    end
  end
end