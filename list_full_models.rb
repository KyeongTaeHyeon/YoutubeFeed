require 'httparty'
require 'json'
require 'dotenv'
Dotenv.load

api_key = ENV['GEMINI_API_KEY']
url = "https://generativelanguage.googleapis.com/v1beta/models?key=#{api_key}"

puts "Fetching full model list..."
response = HTTParty.get(url)

if response.success?
  models = JSON.parse(response.body)['models']
  puts "\n=== All Available Models ==="
  gemini_models = models.select { |m| m['name'].include?('gemini') }
  
  gemini_models.each do |model|
    puts model['name'].gsub('models/', '')
  end
else
  puts "Error: #{response.code} - #{response.body}"
end
