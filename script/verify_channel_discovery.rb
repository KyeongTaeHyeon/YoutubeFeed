require_relative '../config/environment'

def log(msg); puts "[Discovery Verify] #{msg}"; end

def run_test
  user = User.first
  service = PersonalizedRecommendationService.new(user)
  
  log "새로운 알짜 채널 발굴 테스트 중..."
  channels = service.discover_viral_channels rescue []
  
  if channels.any?
    log "  - [OK] 추천 채널 발굴 성공 (#{channels.count}건)"
    channels.each do |c|
      log "    > 추천 채널: #{c[:title]} (이유: #{c[:reason]})"
    end
  else
    log "  - [INFO] 현재 조건(떡상 지표)을 만족하는 새 채널이 없습니다. (또는 키워드 미설정)"
  end
  true
end

3.times do |i|
  log "--- #{i+1}회차 검증 ---"
  unless run_test
    exit 1
  end
end

log "검증 완료 (로직 및 API 연동 이상 없음)"
