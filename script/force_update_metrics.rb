require_relative '../config/environment'

puts "==== [메트릭 강제 업데이트 (Bypass Validation)] ===="
service = YoutubeService.new

Channel.find_each do |channel|
  info = service.fetch_channel_info(channel.channel_id)
  if info && info[:subscriber_count] > 0
    # 유효성 검사 무시하고 업데이트
    channel.update_columns(subscriber_count: info[:subscriber_count])
    puts "✅ '#{channel.title}': #{info[:subscriber_count]}명"
  end
end

puts "
==== [완료] ===="
