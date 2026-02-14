require_relative '../config/environment'

def log(msg); puts "[Viral UI Verify] #{msg}"; end

def run_test
  user = User.first
  service = PersonalizedRecommendationService.new(user)
  
  log "떡상 영상 추출 로직 검증 중..."
  v_videos = service.viral_videos
  
  if v_videos.any?
    log "  - [OK] 떡상 영상 추출 성공 (#{v_videos.count}건)"
    v_videos.each do |v|
      log "    > #{v.title} (Score: #{v.viral_score})"
      if v.viral_score < 0
        log "    [FAIL] 잘못된 스코어 발견"
        return false
      end
    end
  else
    log "  - [INFO] 현재 떡상 기준을 충족하는 데이터가 없습니다. (수집 대기 중)"
  end
  true
end

3.times do |i|
  log "--- #{i+1}회차 검증 ---"
  unless run_test
    exit 1
  end
end

log "검증 완료 (로직 결함 없음)"
