FactoryBot.define do
  factory :contact do
    sequence(:phone_number) { |n| format("+1202555%04d", n % 10_000) }
    name { "Test Contact" }
    status { "active" }
  end
end
