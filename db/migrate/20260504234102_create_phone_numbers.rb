class CreatePhoneNumbers < ActiveRecord::Migration[8.1]
  def change
    create_table :phone_numbers do |t|
      t.string :number, null: false
      t.string :twilio_sid
      t.string :friendly_name
      t.boolean :active, default: true
      t.jsonb :capabilities, default: {}
      t.timestamps
    end
    add_index :phone_numbers, :number, unique: true
  end
end
