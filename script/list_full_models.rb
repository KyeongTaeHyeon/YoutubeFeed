require 'httparty'
require 'json'
require 'dotenv'
Dotenv.load

api_key = ENV['GEMINI_API_KEY']
url = "https://generativelanguage.googleapis.com/v1beta/models?key=#{api_key}"

begin
  response = HTTParty.get(url)
  if response.success?
    models = JSON.parse(response.body)['models']
    puts "사용 가능한 모델 목록:"
    models.each do |m|
      puts "- #{m['name']} (지원 기능: #{m['supportedGenerationMethods'].join(', ')})"
    end
  else
    puts "에러 발생 (#{response.code}): #{response.body}"
  end
rescue => e
  puts "에러: #{e.message}"
end
