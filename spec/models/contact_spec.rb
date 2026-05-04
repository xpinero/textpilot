require "rails_helper"

RSpec.describe Contact, type: :model do
  describe "validations" do
    subject { build(:contact) }

    it { is_expected.to validate_presence_of(:phone_number) }
    it { is_expected.to validate_uniqueness_of(:phone_number) }
  end
end
