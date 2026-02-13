require 'httparty'
require 'json'
require 'dotenv'
Dotenv.load

api_key = ENV['GEMINI_API_KEY']
STDOUT.sync = true

models = [
  'gemini-2.5-flash', 
  'gemini-2.5-pro', 
  'gemini-2.0-flash', 
  'gemini-2.0-flash-001',
  'gemini-2.0-flash-lite-001',
  'gemini-2.0-flash-lite',
  'gemini-2.0-flash-exp-image-generation',
  'gemini-1.5-flash' # Adding older model to check too
]

puts "=== Testing Model Availability & Error Types ==="

models.each do |model|
  url = "https://generativelanguage.googleapis.com/v1beta/models/#{model}:generateContent?key=#{api_key}"
  body = { contents: [{ parts: [{ text: "Test" }] }] }.to_json
  headers = { 'Content-Type' => 'application/json' }

  print "Testing #{model.ljust(35)}: "
  response = HTTParty.post(url, headers: headers, body: body)

  if response.success?
    puts "✅ OK (200)"
  elsif response.code == 429
    puts "⚠️  QUOTA EXCEEDED (429)"
  elsif response.code == 404
    puts "❌ NOT FOUND (404/Invalid Name)"
  else
    puts "❌ ERROR (#{response.code})"
    puts "   #{JSON.parse(response.body)['error']['message'] rescue response.body}"
  end
end
