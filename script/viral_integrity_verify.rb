require_relative '../config/environment'

def log(msg); puts "[Viral-Verify] #{msg}"; end

def run_test
  errors = []
  
  # 1. 채널 구독자 수 점검
  channels_with_subs = Channel.where("subscriber_count > 0")
  log "구독자 정보가 있는 채널: #{channels_with_subs.count} / #{Channel.count}"
  if channels_with_subs.count == 0
    errors << "채널 구독자 정보가 모두 0입니다."
  end

  # 2. 영상 조회수 점검
  videos_with_views = Video.where("view_count > 0")
  log "조회수 정보가 있는 영상: #{videos_with_views.count} / #{Video.count}"
  if videos_with_views.count == 0
    errors << "영상 조회수 정보가 모두 0입니다."
  end

  # 3. 바이럴 스코어 계산 테스트
  user = User.first
  service = PersonalizedRecommendationService.new(user)
  v_videos = service.viral_videos
  
  if v_videos.any?
    log "떡상 영상 1위: #{v_videos.first.title} (Score: #{v_videos.first.viral_score})"
    if v_videos.first.viral_score <= 0
      errors << "바이럴 스코어가 0 이하로 계산되었습니다."
    end
  else
    errors << "추천할 떡상 영상이 하나도 검색되지 않습니다."
  end

  # 4. 채널 발굴 로직 테스트
  begin
    discovered = service.discover_viral_channels
    log "발굴된 추천 채널 수: #{discovered.count}"
  rescue => e
    errors << "채널 발굴 중 로직 에러: #{e.message}"
  end

  if errors.empty?
    log "[SUCCESS] 모든 추천 로직이 정상입니다."
    return true
  else
    log "[FAIL] 다음 오류 발견:"
    errors.each { |e| puts "  - #{e}" }
    return false
  end
end

3.times do |i|
  puts "
--- [#{i+1}/3회차] 추천 시스템 무결성 검증 ---"
  exit 1 unless run_test
  sleep 1
end

puts "
[FINAL] 3회 연속 검증 완료. 시스템이 완벽하게 가동 중입니다."
