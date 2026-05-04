class ProcessMessageJob < ApplicationJob
  queue_as :default

  def perform(message_id)
    message = Message.find(message_id)
    conversation = message.conversation
    contact = message.contact

    matching_templates = ResponseTemplate.find_matching(message.body)
    if matching_templates.any?
      template = matching_templates.first
      rendered_body = template.render_for(contact, conversation)

      if template.ai_enhanced?
        ai_response = AiService.new.generate_response(
          conversation: conversation,
          incoming_message: "Use this template as a base but personalize it: #{rendered_body}"
        )
        rendered_body = ai_response[:response] if ai_response[:success]
      end

      send_and_save_response(rendered_body, conversation, contact, sender_type: "template", confidence: 0.99)
      return
    end

    ai_result = AiService.new.generate_response(
      conversation: conversation,
      incoming_message: message.body
    )

    if ai_result[:success]
      confidence = ai_result[:confidence]
      threshold = AiSetting.find_by(key: "confidence_threshold")&.value.to_f
      threshold = AiService::CONFIDENCE_THRESHOLD if threshold <= 0.0

      if confidence >= threshold
        send_and_save_response(
          ai_result[:response],
          conversation,
          contact,
          sender_type: "ai",
          confidence: confidence
        )
      else
        save_pending_message(
          ai_result[:response],
          conversation,
          contact,
          confidence: confidence
        )
        conversation.update!(status: "pending_human")
        notify_dashboard_of_pending(conversation)
      end
    else
      conversation.update!(status: "pending_human")
      notify_dashboard_of_pending(conversation)
    end
  end

  private

  def send_and_save_response(body, conversation, contact, sender_type:, confidence:)
    twilio = TwilioService.new
    result = twilio.send_message(
      to: contact.phone_number,
      from: conversation.twilio_phone_number,
      body: body
    )

    status = result[:success] ? "sent" : "failed"
    msg = conversation.messages.create!(
      contact: contact,
      body: body,
      direction: "outbound",
      status: status,
      sender_type: sender_type,
      twilio_sid: result[:sid],
      ai_confidence: confidence,
      sent_at: Time.current
    )

    broadcast_outbound_message(msg, conversation)
  rescue ArgumentError => e
    Rails.logger.error "Twilio send skipped: #{e.message}"
    conversation.messages.create!(
      contact: contact,
      body: body,
      direction: "outbound",
      status: "failed",
      sender_type: sender_type,
      ai_confidence: confidence
    )
  end

  def save_pending_message(body, conversation, contact, confidence:)
    msg = conversation.messages.create!(
      contact: contact,
      body: body,
      direction: "outbound",
      status: "queued_for_review",
      sender_type: "ai",
      ai_confidence: confidence
    )
    broadcast_pending_message(msg, conversation)
  end

  def broadcast_outbound_message(message, conversation)
    Turbo::StreamsChannel.broadcast_append_to(
      "conversation_#{conversation.id}_messages",
      target: "messages",
      partial: "messages/message",
      locals: { message: message }
    )

    Turbo::StreamsChannel.broadcast_replace_to(
      "inbox",
      target: "conversation_item_#{conversation.id}",
      partial: "conversations/conversation_item",
      locals: { conversation: conversation.reload }
    )
  end

  def broadcast_pending_message(message, conversation)
    Turbo::StreamsChannel.broadcast_replace_to(
      "inbox",
      target: "conversation_item_#{conversation.id}",
      partial: "conversations/conversation_item",
      locals: { conversation: conversation.reload }
    )
  end

  def notify_dashboard_of_pending(conversation)
    Turbo::StreamsChannel.broadcast_replace_to(
      "inbox",
      target: "conversation_item_#{conversation.id}",
      partial: "conversations/conversation_item",
      locals: { conversation: conversation.reload }
    )
  end
end
