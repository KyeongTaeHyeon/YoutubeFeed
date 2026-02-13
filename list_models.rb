require 'httparty'
require 'json'
require 'dotenv'
Dotenv.load

api_key = ENV['GEMINI_API_KEY']
url = "https://generativelanguage.googleapis.com/v1beta/models?key=#{api_key}"

puts "Fetching available models..."
response = HTTParty.get(url)

if response.success?
  models = JSON.parse(response.body)['models']
  puts "\n=== Available Gemini Models ==="
  models.each do |model|
    next unless model['name'].include?('gemini')
    puts "- #{model['name'].gsub('models/', '')} (#{model['displayName']})"
  end
else
  puts "Error: #{response.code} - #{response.body}"
end
