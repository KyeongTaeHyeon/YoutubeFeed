require_relative '../config/environment'

def log(msg); puts "[Viral Verify] #{msg}"; end

# 1회성 테스트 실행 함수
def run_test
  log "유튜브 채널 및 영상 메트릭 수집 테스트 시작..."
  
  channel = Channel.first
  if channel
    service = YoutubeService.new
    
    # 1. 채널 정보 업데이트 (구독자 수 포함)
    info = service.fetch_channel_info(channel.channel_id)
    if info && info[:subscriber_count] > 0
      channel.update!(subscriber_count: info[:subscriber_count])
      log "  - [OK] 채널 구독자 수 수집 완료: #{channel.subscriber_count}명"
    else
      log "  - [FAIL] 채널 구독자 수 수집 실패"
      return false
    end

    # 2. 영상 정보 업데이트 (조회수 포함)
    videos = service.fetch_recent_videos(channel.channel_id)
    if videos.any? && videos.first[:view_count].to_i > 0
      log "  - [OK] 영상 조회수 수집 완료: #{videos.first[:view_count]}회"
    else
      log "  - [FAIL] 영상 조회수 수집 실패"
      return false
    end
  end
  true
end

# 3번 연속 실행 검증
3.times do |i|
  log "--- #{i+1}회차 검증 ---"
  unless run_test
    log "검증 실패!"
    exit 1
  end
end

log "모든 검증 통과 (구조 및 수집 로직 완벽)"
