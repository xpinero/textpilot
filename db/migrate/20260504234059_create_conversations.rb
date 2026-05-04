class CreateConversations < ActiveRecord::Migration[8.1]
  def change
    create_table :conversations do |t|
      t.references :contact, null: false, foreign_key: true
      t.string :status, default: "open"
      t.string :channel, default: "sms"
      t.string :twilio_phone_number
      t.jsonb :ai_context, default: {}
      t.integer :unread_count, default: 0
      t.datetime :last_message_at
      t.timestamps
    end
    add_index :conversations, :status
    add_index :conversations, :last_message_at
  end
end
