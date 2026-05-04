class AiSettingsController < ApplicationController
  def index
    @settings = AiSetting.order(:key)
    @system_prompt = AiSetting.find_or_initialize_by(key: "system_prompt")
    @confidence_threshold = AiSetting.find_or_initialize_by(key: "confidence_threshold")
    @auto_respond = AiSetting.find_or_initialize_by(key: "auto_respond")
  end

  def update
    permitted = params.require(:ai_settings).permit(:system_prompt, :confidence_threshold, :auto_respond)
    permitted.each do |key, value|
      setting = AiSetting.find_or_initialize_by(key: key.to_s)
      setting.update!(value: value)
    end
    redirect_to ai_settings_path, notice: "AI settings saved."
  end
end
