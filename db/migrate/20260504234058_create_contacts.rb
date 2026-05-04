class CreateContacts < ActiveRecord::Migration[8.1]
  def change
    create_table :contacts do |t|
      t.string :phone_number, null: false
      t.string :name
      t.string :status, default: "active"
      t.jsonb :metadata, default: {}
      t.text :notes
      t.datetime :opted_out_at
      t.timestamps
    end
    add_index :contacts, :phone_number, unique: true
    add_index :contacts, :status
  end
end
