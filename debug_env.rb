require 'dotenv'
Dotenv.load('c:/Users/proxo/Desktop/개발/YoutubeFeed/.env')

puts "Hard reload of .env..."
key = ENV['YOUTUBE_API_KEY']
puts "API Key present: #{key.present?}"
if key.present?
  puts "First 5 chars: #{key[0..4]}..."
  
  service = YoutubeService.new(api_key: key)
  begin
    info = service.fetch_channel_info("https://www.youtube.com/@GoogleDevelopers")
    puts "API Test Result: #{info ? 'SUCCESS' : 'FAILURE'}"
    puts info.inspect if info
  rescue => e
    puts "API Error: #{e.message}"
  end
else
  puts ".env file content:"
  puts File.read('c:/Users/proxo/Desktop/개발/YoutubeFeed/.env')
end
