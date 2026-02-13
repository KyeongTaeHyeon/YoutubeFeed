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
  'gemini-2.0-flash-lite',
  'gemini-1.5-flash',
  'gemini-1.5-pro'
]

puts "=== Model Verification ==="

models.each do |model|
  url = "https://generativelanguage.googleapis.com/v1beta/models/#{model}:generateContent?key=#{api_key}"
  body = { contents: [{ parts: [{ text: "Hi" }] }] }.to_json
  headers = { 'Content-Type' => 'application/json' }

  print "#{model}: "
  response = HTTParty.post(url, headers: headers, body: body)

  if response.success?
    puts "OK"
  elsif response.code == 429
    puts "QUOTA_EXCEEDED"
  elsif response.code == 404
    puts "NOT_FOUND"
  else
    puts "ERROR_#{response.code}"
  end
  sleep 0.5
end
