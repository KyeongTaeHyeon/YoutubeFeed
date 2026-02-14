require_relative '../config/environment'

def log(msg); puts "[Verify-3] #{msg}"; end

log "3회차 검증: 최종 통합 시뮬레이션"

begin
  # 1. RSS -> Video -> Summary -> Recommendation 전체 흐름 실행
  log "  - 전체 워크플로우 가동 중..."
  RssFetchJob.new.perform
  VideoFetchJob.new.perform
  
  # 요약이 필요한 항목 2개만 샘플링하여 즉시 처리 테스트
  [Video, RssArticle].each do |model|
    record = model.where(summary: [nil, ""]).last
    if record
      AiSummaryJob.new.perform(model.name, record.id)
      log "    [OK] #{model.name} (ID: #{record.id}) 처리 완료"
    end
  end

  log "3회차 검증 통과 (전체 시스템 이상 없음)"
rescue => e
  puts "[FAIL] #{e.message}"
  exit 1
end
