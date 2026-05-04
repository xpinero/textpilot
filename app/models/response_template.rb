class ResponseTemplate < ApplicationRecord
  belongs_to :user

  validates :name, presence: true
  validates :body, presence: true

  scope :active, -> { where(active: true) }

  def self.find_matching(text)
    return [] if text.blank?

    active.select do |template|
      template.trigger_keywords.any? do |keyword|
        text.downcase.include?(keyword.downcase)
      end
    end
  end

  def render_for(contact, conversation)
    body
      .gsub("{{name}}", contact.display_name)
      .gsub("{{phone}}", contact.phone_number)
  end
end
