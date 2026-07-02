class CreateJoinTableTasksTags < ActiveRecord::Migration[8.0]
  def change
    create_join_table :tasks, :tags do |t|
      t.index [:task_id, :tag_id], unique: true
      t.index [:tag_id, :task_id]
    end
  end
end