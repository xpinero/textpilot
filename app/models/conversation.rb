class Conversation < ApplicationRecord
  belongs_to :contact
  has_many :messages, dependent: :destroy

  scope :open, -> { where(status: "open") }
  scope :pending_ai, -> { where(status: "pending_ai") }
  scope :pending_human, -> { where(status: "pending_human") }
  scope :recent, -> { order(last_message_at: :desc) }

  def latest_message
    messages.order(created_at: :desc).first
  end

  def ai_conversation_history
    messages.order(created_at: :asc).last(20).map do |msg|
      {
        role: msg.direction == "inbound" ? "user" : "assistant",
        content: msg.body
      }
    end
  end

  def mark_read!
    update!(unread_count: 0)
  end
end
