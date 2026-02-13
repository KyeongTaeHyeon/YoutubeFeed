require 'httparty'
require 'json'
require 'dotenv'
Dotenv.load

api_key = ENV['GEMINI_API_KEY']
models = ['gemini-2.5-flash', 'gemini-2.5-pro', 'gemini-2.0-flash']

puts "=== Testing Model Availability ==="

models.each do |model|
  url = "https://generativelanguage.googleapis.com/v1beta/models/#{model}:generateContent?key=#{api_key}"
  body = { contents: [{ parts: [{ text: "Test" }] }] }.to_json
  headers = { 'Content-Type' => 'application/json' }

  print "Testing #{model}... "
  response = HTTParty.post(url, headers: headers, body: body)

  if response.success?
    puts "✅ OK (200)"
  else
    puts "❌ FAILED (#{response.code})"
    puts "   Error: #{JSON.parse(response.body)['error']['message'] rescue response.body}"
  end
end
