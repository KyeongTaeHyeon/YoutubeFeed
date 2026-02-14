require_relative '../config/environment'

puts "==== [Viral Data Check] ===="
videos_with_views = Video.where("view_count > 0")
channels_with_subs = Channel.where("subscriber_count > 0")

puts "조회수 정보가 있는 영상: #{videos_with_views.count}건"
puts "구독자 정보가 있는 채널: #{channels_with_subs.count}건"

if videos_with_views.any?
  puts "
상위 5개 떡상 후보:"
  videos_with_views.joins(:channel).order(Arel.sql("CAST(view_count AS FLOAT) / NULLIF(subscriber_count, 0) DESC")).limit(5).each do |v|
    puts "- #{v.title[0..30]}... (Score: #{v.viral_score})"
  end
else
  puts "
[⚠️ ALERT] 조회수 데이터가 모두 0입니다. YoutubeService가 메트릭을 수집하지 못했습니다."
end
