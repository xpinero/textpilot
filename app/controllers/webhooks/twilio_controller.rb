module Webhooks
  class TwilioController < ActionController::Base
    skip_forgery_protection
    before_action :validate_twilio_signature

    def inbound_sms
      IncomingMessageHandler.new(params).handle
      render plain: "", status: :ok
    end

    private

    def validate_twilio_signature
      twilio = TwilioService.new
      signature = request.headers["X-Twilio-Signature"]
      url = request.original_url

      if twilio_auth_token.blank?
        if Rails.env.development?
          Rails.logger.warn "Twilio auth token missing; skipping webhook signature validation"
          return
        end
        render plain: "Forbidden", status: :forbidden
        return
      end

      unless twilio.validate_webhook(params.to_unsafe_h, signature, url)
        render plain: "Forbidden", status: :forbidden
      end
    end

    def twilio_auth_token
      Rails.application.credentials.dig(:twilio, :auth_token).presence ||
        ENV["TWILIO_AUTH_TOKEN"]
    end
  end
end
