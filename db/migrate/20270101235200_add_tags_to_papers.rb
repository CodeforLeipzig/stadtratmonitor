class AddTagsToPapers < ActiveRecord::Migration[8.1]
  def change
    add_column :papers, :tags, :text, null: false, default: '[]'
  end
end
