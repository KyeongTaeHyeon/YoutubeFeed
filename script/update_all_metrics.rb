require_relative '../config/environment'

puts "==== [전체 메트릭 강제 업데이트 시작] ===="
service = YoutubeService.new

Channel.find_each do |channel|
  print "채널 '#{channel.title}' 정보 가져오는 중... "
  info = service.fetch_channel_info(channel.channel_id)
  if info && info[:subscriber_count] > 0
    channel.update!(subscriber_count: info[:subscriber_count])
    puts "✅ #{channel.subscriber_count}명 완료"
  else
    puts "❌ 실패"
  end
  sleep 1 # 할당량 보호
end

puts "
==== [완료] 이제 추천 페이지를 새로고침 해보세요. ===="
