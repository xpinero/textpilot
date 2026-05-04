user = User.find_or_initialize_by(email: "admin@textpilot.com")
user.password = "password123!"
user.password_confirmation = "password123!"
user.save!

templates = [
  {
    name: "Greeting",
    body: "Hi {{name}}! Thanks for reaching out. How can we help you today?",
    trigger_keywords: [ "hello", "hi", "hey", "start" ],
    ai_enhanced: false
  },
  {
    name: "Hours",
    body: "Our hours are Mon-Fri 9am-5pm EST. We'll get back to you during business hours!",
    trigger_keywords: [ "hours", "open", "schedule", "when" ],
    ai_enhanced: false
  },
  {
    name: "Pricing",
    body: "For pricing info, please visit our website or reply with your specific needs and we'll get you a custom quote!",
    trigger_keywords: [ "price", "cost", "how much", "pricing", "rate" ],
    ai_enhanced: true
  }
]

templates.each do |t|
  tmpl = ResponseTemplate.find_or_initialize_by(name: t[:name])
  tmpl.assign_attributes(
    body: t[:body],
    trigger_keywords: t[:trigger_keywords],
    ai_enhanced: t[:ai_enhanced],
    active: true,
    user: user
  )
  tmpl.save!
end

AiSetting.find_or_create_by!(key: "confidence_threshold") { |s| s.value = "0.85" }
AiSetting.find_or_create_by!(key: "auto_respond") { |s| s.value = "true" }
AiSetting.find_or_create_by!(key: "system_prompt") { |s| s.value = "" }

puts "Seeded successfully! Sign in: admin@textpilot.com / password123!"
