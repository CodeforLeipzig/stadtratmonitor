class CreateOriginatorAttributes < ActiveRecord::Migration[8.1]
  def change
    create_table :originator_attributes do |t|
      t.references :originator, null: false, foreign_key: true
      t.string :key, null: false
      t.text :value, null: false

      t.timestamps
    end
    add_index :originator_attributes, %i[originator_id key], unique: true
  end
end
