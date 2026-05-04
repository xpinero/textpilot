class IncomingMessageHandler
  def initialize(params)
    @from = params[:From]
    @to = params[:To]
    @body = params[:Body]&.strip
    @twilio_sid = params[:MessageSid]
  end

  def handle
    return handle_opt_out if opt_out_message?

    contact = find_or_create_contact
    return { status: :opted_out } if contact.opted_out?

    conversation = find_or_create_conversation(contact)
    message = create_inbound_message(conversation, contact)
    return { status: :duplicate } unless message

    broadcast_new_message(message, conversation)

    ProcessMessageJob.perform_later(message.id)

    { status: :ok, message_id: message.id }
  end

  private

  def opt_out_message?
    %w[stop unsubscribe quit cancel end].include?(@body&.downcase)
  end

  def handle_opt_out
    contact = Contact.find_by(phone_number: @from)
    contact&.opt_out!
    begin
      TwilioService.new.send_message(
        to: @from,
        from: @to,
        body: "You have been unsubscribed. Reply START to resubscribe."
      )
    rescue ArgumentError => e
      Rails.logger.warn "Twilio opt-out reply skipped: #{e.message}"
    end
    { status: :opted_out }
  end

  def find_or_create_contact
    Contact.find_or_create_by!(phone_number: @from) do |c|
      c.status = "active"
    end
  end

  def find_or_create_conversation(contact)
    conversation = contact.conversations.open.order(last_message_at: :desc).first
    conversation || contact.conversations.create!(
      status: "open",
      twilio_phone_number: @to,
      last_message_at: Time.current
    )
  end

  def create_inbound_message(conversation, contact)
    if @twilio_sid.present? && conversation.messages.exists?(twilio_sid: @twilio_sid)
      return nil
    end

    conversation.messages.create!(
      contact: contact,
      body: @body.presence || "",
      direction: "inbound",
      status: "delivered",
      sender_type: "contact",
      twilio_sid: @twilio_sid,
      sent_at: Time.current
    )
  end

  def broadcast_new_message(message, conversation)
    conversation.reload

    Turbo::StreamsChannel.broadcast_append_to(
      "conversation_#{conversation.id}_messages",
      target: "messages",
      partial: "messages/message",
      locals: { message: message }
    )

    if conversation.messages.count == 1
      Turbo::StreamsChannel.broadcast_prepend_to(
        "inbox",
        target: "conversation_list",
        partial: "conversations/conversation_item",
        locals: { conversation: conversation }
      )
    else
      Turbo::StreamsChannel.broadcast_replace_to(
        "inbox",
        target: "conversation_item_#{conversation.id}",
        partial: "conversations/conversation_item",
        locals: { conversation: conversation }
      )
    end
  end
end
