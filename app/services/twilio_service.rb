class TwilioService
  def send_message(to:, from:, body:)
    message = client.messages.create(
      to: to,
      from: from,
      body: body
    )
    { success: true, sid: message.sid, status: message.status }
  rescue Twilio::REST::RestError => e
    Rails.logger.error "Twilio error: #{e.message}"
    { success: false, error: e.message }
  end

  def validate_webhook(params, signature, url)
    token = twilio_auth_token
    return false if token.blank?

    validator = Twilio::Security::RequestValidator.new(token)
    validator.validate(url, stringify_params(params), signature)
  end

  private

  def client
    sid = twilio_account_sid
    token = twilio_auth_token
    raise ArgumentError, "Twilio credentials missing" if sid.blank? || token.blank?

    @client ||= Twilio::REST::Client.new(sid, token)
  end

  def stringify_params(params)
    params.transform_keys(&:to_s)
  end

  def twilio_account_sid
    Rails.application.credentials.dig(:twilio, :account_sid).presence ||
      ENV["TWILIO_ACCOUNT_SID"]
  end

  def twilio_auth_token
    Rails.application.credentials.dig(:twilio, :auth_token).presence ||
      ENV["TWILIO_AUTH_TOKEN"]
  end
end
