require "rails_helper"

RSpec.describe User, type: :model do
  it "uses Devise database authentication" do
    expect(described_class.devise_modules).to include(:database_authenticatable)
  end
end
