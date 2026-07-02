class CreateTaskTags < ActiveRecord::Migration[8.0]
  def change
    create_table :task_tags do |t|
      t.references :task, null: false, foreign_key: { on_delete: :cascade } # Каскадное удаление связей
      t.references :tag, null: false, foreign_key: { on_delete: :cascade }

      t.timestamps
    end
    add_index :task_tags, [:task_id, :tag_id], unique: true
  end
end