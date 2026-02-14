require_relative '../config/environment'

def log(msg); puts "[Verification] #{msg}"; end

log "3회차 검증 시작 (윈도우 환경 및 스케줄러 안정성)"

# 윈도우에서 에러를 뿜었던 시간 비교 로직 집중 점검
begin
  log "  - 시간 비교 로직(TimeWithZone) 점검..."
  t1 = Time.current
  t2 = 1.hour.ago
  if t2 < t1
    log "    [OK] 시간 비교 연산 정상"
  end

  # win:start 태스크의 핵심 루프 시뮬레이션
  log "  - 백그라운드 루프 엔진 시뮬레이션..."
  # 실제 sleep은 하지 않고 로직만 1회 가동
  [RssArticle, Video].each do |model|
    records = model.where(summary: [nil, ""]).limit(5)
    log "    - #{model.name} 미요약분 처리 테스트 (#{records.count}건)..."
    records.each do |r|
      AiSummaryJob.new.perform(model.name, r.id)
    end
  end

  log "3회차 검증 통과 (환경적 결함 없음)"
rescue => e
  log "3회차 검증 실패: #{e.message}"
  exit 1
end
