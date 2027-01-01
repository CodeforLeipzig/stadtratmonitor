class CreateOriginators < ActiveRecord::Migration[8.1]
  def change
    create_table :originators do |t|
      t.string :name, null: false

      t.timestamps
    end
    add_index :originators, :name, unique: true
  end
end
