class CreateMessages < ActiveRecord::Migration[8.1]
  def change
    create_table :messages do |t|
      t.references :conversation, null: false, foreign_key: true
      t.references :contact, null: false, foreign_key: true
      t.text :body, null: false
      t.string :direction, null: false
      t.string :status, default: "pending"
      t.string :twilio_sid
      t.string :sender_type
      t.references :user, null: true, foreign_key: true
      t.decimal :ai_confidence, precision: 5, scale: 4
      t.jsonb :metadata, default: {}
      t.datetime :sent_at
      t.timestamps
    end
    add_index :messages, :direction
    add_index :messages, :status
    add_index :messages, :twilio_sid, unique: true, where: "twilio_sid IS NOT NULL"
  end
end
