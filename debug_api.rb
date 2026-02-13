service = YoutubeService.new
puts "API Key present: #{ENV['YOUTUBE_API_KEY'].present?}"
puts "API Key: #{ENV['YOUTUBE_API_KEY'].to_s[0..5]}..."

test_url = "https://www.youtube.com/@GoogleDevelopers"
puts "\nTesting with URL: #{test_url}"

begin
  info = service.fetch_channel_info(test_url)
  if info
    puts "Success! Found channel: #{info[:title]}"
    puts "Channel ID: #{info[:channel_id]}"
  else
    puts "Failed to find channel."
  end
rescue => e
  puts "Error: #{e.message}"
  puts e.backtrace
end
