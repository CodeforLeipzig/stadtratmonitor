class CreateOriginatorSplits < ActiveRecord::Migration[8.1]
  def change
    create_table :originator_splits do |t|
      t.string :variant, null: false
      t.text :parts, null: false

      t.timestamps
    end
    add_index :originator_splits, :variant, unique: true
  end
end
