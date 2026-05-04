# For manually triggered outbound messages from the dashboard
class SendMessageJob < ApplicationJob
  queue_as :default

  def perform(message_id)
    message = Message.find(message_id)
    return unless message.status == "queued_for_review" || message.status == "pending"

    result = TwilioService.new.send_message(
      to: message.contact.phone_number,
      from: message.conversation.twilio_phone_number,
      body: message.body
    )

    if result[:success]
      message.update!(status: "sent", twilio_sid: result[:sid], sent_at: Time.current)
    else
      message.update!(status: "failed")
    end
  rescue ArgumentError => e
    Rails.logger.error "SendMessageJob: #{e.message}"
    message.update!(status: "failed")
  end
end
