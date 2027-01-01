class AllowMultipleOriginatorAttributeValues < ActiveRecord::Migration[8.1]
  def up
    remove_index :originator_attributes, %i[originator_id key]
    add_index :originator_attributes, %i[originator_id key]
  end

  def down
    remove_index :originator_attributes, %i[originator_id key]
    add_index :originator_attributes, %i[originator_id key], unique: true
  end
end
