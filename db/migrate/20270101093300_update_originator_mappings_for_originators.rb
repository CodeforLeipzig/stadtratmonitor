class UpdateOriginatorMappingsForOriginators < ActiveRecord::Migration[8.1]
  def change
    remove_column :originator_mappings, :canonical, :string
    add_reference :originator_mappings, :originator, null: false, foreign_key: true
  end
end
