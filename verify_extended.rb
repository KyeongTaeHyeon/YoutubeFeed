require 'httparty'
require 'json'
require 'dotenv'
Dotenv.load

api_key = ENV['GEMINI_API_KEY']
STDOUT.sync = true

# Extended list based on known Google models
models = [
  'gemini-2.5-flash',
  'gemini-2.5-pro',
  'gemini-2.0-flash',
  'gemini-2.0-flash-lite',
  'gemini-2.0-flash-001',
  'gemini-2.0-flash-lite-001',
  'gemini-1.5-flash-latest',
  'gemini-1.5-flash-001',
  'gemini-1.5-flash-002',
  'gemini-1.5-pro-latest',
  'gemini-1.5-pro-001',
  'gemini-1.5-pro-002',
  'gemini-1.0-pro',
  'gemini-pro'
]

puts "=== Extended Model Verification ==="

valid_models = []

models.each do |model|
  url = "https://generativelanguage.googleapis.com/v1beta/models/#{model}:generateContent?key=#{api_key}"
  body = { contents: [{ parts: [{ text: "Hi" }] }] }.to_json
  headers = { 'Content-Type' => 'application/json' }

  print "#{model.ljust(30)}: "
  response = HTTParty.post(url, headers: headers, body: body)

  if response.success?
    puts "✅ OK"
    valid_models << model
  elsif response.code == 429
    puts "⚠️  QUOTA (Valid)"
    valid_models << model
  elsif response.code == 404
    puts "❌ NOT FOUND"
  else
    puts "❌ ERROR #{response.code}"
  end
  sleep 0.5
end

puts "\nValid Models found: #{valid_models.size}"
puts valid_models
