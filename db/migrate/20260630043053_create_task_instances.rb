class CreateTaskInstances < ActiveRecord::Migration[8.0]
  def change
    create_table :task_instances do |t|
      t.references :task, null: false, foreign_key: { on_delete: :cascade }
      t.date :occurrence_date, null: false
      t.string :status, null: false, default: 'pending'
      
      # Поля для бонуса ("отрыв" экземпляра от правила)
      t.string :overridden_title
      t.text :overridden_description
      t.datetime :rescheduled_at

      t.timestamps
    end

    # Уникальность: одна задача — одна дата — одно состояние
    add_index :task_instances, [:task_id, :occurrence_date], unique: true
    add_index :task_instances, :occurrence_date
  end
end