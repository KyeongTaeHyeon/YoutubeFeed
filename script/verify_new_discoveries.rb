require_relative '../config/environment'

def log(msg); puts "[Discovery-Verify] #{msg}"; end

def run_test
  user = User.first
  service = PersonalizedRecommendationService.new(user)
  
  log "새로운 떡상 영상(구독 안 한 채널) 발굴 테스트 시작..."
  new_videos = service.discover_new_viral_videos
  
  if new_videos.any?
    log "  - 발굴된 영상 수: #{new_videos.count}개"
    
    # 구독 여부 전수 검사
    existing_ids = user.channels.pluck(:channel_id)
    new_videos.each do |v|
      if existing_ids.include?(v[:channel_id])
        log "[FAIL] 이미 구독 중인 채널이 발견되었습니다: #{v[:channel_title]}"
        return false
      else
        log "[SUCCESS] 신규 채널 확인: #{v[:channel_title]} (Score: #{v[:viral_score]}배)"
      end
    end
  else
    log "[INFO] 현재 조건에 맞는 새로운 떡상 영상이 유튜브에 없습니다."
  end
  true
end

3.times do |i|
  puts "
--- [#{i+1}/3회차] 신규 채널 발굴 무결성 검증 ---"
  exit 1 unless run_test
  sleep 2
end

puts "
[FINAL SUCCESS] 이제 진짜로 '내가 모르는 새로운 떡상 정보'만 보여줍니다."
