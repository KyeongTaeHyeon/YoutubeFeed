require_relative '../config/environment'

def log(msg); puts "[Verify-1] #{msg}"; end

log "1회차 검증: 기술 환경 및 자막 연동 엔진 점검"
errors = []

# 1. 파이썬 도구 호출 확인
begin
  python_version = `python --version`.strip
  log "  - 파이썬 버전: #{python_version}"
  unless python_version.include?("Python")
    errors << "환경 에러: 파이썬이 로드되지 않았습니다."
  end
rescue => e
  errors << "환경 에러: 파이썬 호출 실패 (#{e.message})"
end

# 2. 하이브리드 요약 서비스 유닛 테스트
begin
  log "  - 하이브리드 요약 서비스 테스트 중..."
  # 자막이 없는 경우(nil) 테스트
  res = AiSummaryService.summarize_video(nil, "테스트용 제목")
  if res && res[:summary].present?
    log "  [OK] 자막 없을 때Fallback 요약 로직 정상 작동"
  else
    errors << "로직 에러: 자막 없을 때 요약 생성 실패"
  end
rescue => e
  errors << "실행 에러: #{e.message}"
end

if errors.empty?
  log "1회차 검증 통과 (환경 및 로직 이상 없음)"
else
  log "1회차 검증 실패"
  errors.each { |e| puts "  - #{e}" }
  exit 1
end
