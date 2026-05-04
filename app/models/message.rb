class Message < ApplicationRecord
  belongs_to :conversation
  belongs_to :contact
  belongs_to :user, optional: true

  scope :inbound, -> { where(direction: "inbound") }
  scope :outbound, -> { where(direction: "outbound") }
  scope :pending_review, -> { where(status: "queued_for_review") }

  after_create :update_conversation_timestamp

  def inbound?
    direction == "inbound"
  end

  def outbound?
    direction == "outbound"
  end

  def ai_generated?
    sender_type == "ai"
  end

  def high_confidence?
    ai_confidence.present? && ai_confidence >= 0.85
  end

  private

  def update_conversation_timestamp
    conversation.update_columns(
      last_message_at: created_at,
      unread_count: conversation.unread_count + (inbound? ? 1 : 0)
    )
  end
end
