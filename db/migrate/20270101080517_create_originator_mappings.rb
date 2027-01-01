class CreateOriginatorMappings < ActiveRecord::Migration[8.1]
  def change
    create_table :originator_mappings do |t|
      t.string :variant, null: false
      t.string :canonical, null: false

      t.timestamps
    end
    add_index :originator_mappings, :variant, unique: true
  end
end
