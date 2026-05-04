require "faraday/retry"

class AiService
  CLAUDE_API_URL = "https://api.anthropic.com/v1/messages"
  MODEL = "claude-sonnet-4-20250514"
  CONFIDENCE_THRESHOLD = 0.85

  def initialize
    @api_key = anthropic_api_key
    @conn = Faraday.new(url: CLAUDE_API_URL) do |f|
      f.request :json
      f.response :json
      f.request :retry, max: 2
      f.adapter Faraday.default_adapter
    end
  end

  def generate_response(conversation:, incoming_message:)
    return { success: false, error: "Anthropic API key missing" } if @api_key.blank?

    system_prompt = build_system_prompt
    messages = build_messages(conversation, incoming_message)

    response = @conn.post do |req|
      req.headers["x-api-key"] = @api_key
      req.headers["anthropic-version"] = "2023-06-01"
      req.body = {
        model: MODEL,
        max_tokens: 500,
        system: system_prompt,
        messages: messages
      }
    end

    if response.success?
      content = response.body.dig("content", 0, "text")
      confidence = estimate_confidence(response.body, content)
      { success: true, response: content, confidence: confidence }
    else
      err = response.body.is_a?(Hash) ? (response.body["error"] || response.body[:error]) : nil
      msg = err.is_a?(Hash) ? (err["message"] || err[:message]) : err.to_s
      { success: false, error: msg.presence || "Anthropic request failed" }
    end
  rescue StandardError => e
    Rails.logger.error "AI Service error: #{e.message}"
    { success: false, error: e.message }
  end

  def classify_intent(message_body)
    return "other" if @api_key.blank?

    response = @conn.post do |req|
      req.headers["x-api-key"] = @api_key
      req.headers["anthropic-version"] = "2023-06-01"
      req.body = {
        model: MODEL,
        max_tokens: 100,
        messages: [
          {
            role: "user",
            content: <<~PROMPT
              Classify this SMS message intent in ONE word from this list:
              [greeting, question, complaint, opt_out, confirmation, appointment, pricing, support, other]

              Message: "#{message_body}"

              Respond with ONLY the single intent word, nothing else.
            PROMPT
          }
        ]
      }
    end

    if response.success?
      response.body.dig("content", 0, "text").to_s.strip.downcase
    else
      "other"
    end
  end

  private

  def anthropic_api_key
    Rails.application.credentials.dig(:anthropic, :api_key).presence ||
      ENV["ANTHROPIC_API_KEY"]
  end

  def build_system_prompt
    custom_prompt = AiSetting.find_by(key: "system_prompt")&.value
    custom_prompt.presence || default_system_prompt
  end

  def default_system_prompt
    <<~PROMPT
      You are a helpful SMS assistant for a business. Your job is to respond to incoming text messages
      in a friendly, concise, and professional manner. Keep responses under 160 characters when possible
      (standard SMS length). If you cannot confidently answer a question, acknowledge it and say a human
      will follow up. Never make up information about pricing, policies, or specifics you don't know.
      Always be warm and helpful.
    PROMPT
  end

  def build_messages(conversation, incoming_message)
    history = conversation.ai_conversation_history
    history << { role: "user", content: incoming_message }
    history
  end

  def estimate_confidence(_response_body, content)
    score = 0.90
    content = content.to_s

    uncertainty_phrases = ["i'm not sure", "i don't know", "you may want to contact",
                           "i cannot", "human will follow", "not certain"]
    if uncertainty_phrases.any? { |phrase| content.downcase.include?(phrase) }
      score -= 0.30
    end

    score -= 0.10 if content.length < 10

    [ score, 0.0 ].max.round(4)
  end
end
