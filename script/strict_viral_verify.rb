require_relative '../config/environment'

def log(msg); puts "[Final-Viral-Verify] #{msg}"; end

def run_test
  user = User.first
  service = PersonalizedRecommendationService.new(user)
  v_videos = service.viral_videos
  
  log "필터링 테스트: 1.0 미만 영상이 포함되어 있는가?"
  
  if v_videos.any?
    invalid = v_videos.select { |v| v.viral_score < 1.0 }
    if invalid.any?
      log "[FAIL] 1.0 미만인 영상이 발견되었습니다: #{invalid.first.viral_score}배"
      return false
    else
      log "[SUCCESS] 모든 리스트가 1.0배 이상의 진짜 떡상 영상입니다."
    end
  else
    log "[INFO] 현재 DB에 1.0배 이상의 영상이 없습니다. (정상 필터링 중)"
  end
  true
end

3.times do |i|
  puts "
--- [#{i+1}/3회차] 엄격한 떡상 기준 검증 ---"
  exit 1 unless run_test
end

puts "
[COMPLETED] 이제 더 이상 쪽박 영상을 떡상이라 부르지 않습니다."
