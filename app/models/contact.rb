class Contact < ApplicationRecord
  has_many :conversations, dependent: :destroy
  has_many :messages, dependent: :destroy

  validates :phone_number, presence: true, uniqueness: true
  validate :valid_phone_number_format

  scope :active, -> { where(status: "active") }
  scope :opted_out, -> { where(status: "opted_out") }

  def opted_out?
    status == "opted_out"
  end

  def opt_out!
    update!(status: "opted_out", opted_out_at: Time.current)
  end

  def display_name
    name.presence || phone_number
  end

  private

  def valid_phone_number_format
    return if phone_number.blank?

    unless Phonelib.valid?(phone_number)
      errors.add(:phone_number, "is not a valid phone number")
    end
  end
end
