class CreateTagMappings < ActiveRecord::Migration[8.1]
  def change
    create_table :tag_mappings do |t|
      t.string :variant, null: false
      t.string :canonical, null: false

      t.timestamps
    end
    add_index :tag_mappings, :variant, unique: true
  end
end
