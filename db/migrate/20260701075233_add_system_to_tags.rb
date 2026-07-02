class AddSystemToTags < ActiveRecord::Migration[8.1]
  def change
    add_column :tags, :system, :boolean
  end
end
