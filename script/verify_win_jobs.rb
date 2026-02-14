# 직접 검증용 스크립트
require_relative '../config/environment'

puts "[Verification] 시작: 데이터 수집 및 AI 요약 로직 검증..."

def test_run
  # 1. RSS 수집
  begin
    puts "  - RSS 수집 중..."
    RssFetchJob.new.perform
    puts "  [OK] RSS 수집 성공"
  rescue => e
    puts "  [FAIL] RSS 에러: #{e.message}"
    exit 1
  end

  # 2. 유튜브 수집
  begin
    puts "  - 유튜브 수집 중..."
    VideoFetchJob.new.perform
    puts "  [OK] 유튜브 수집 성공"
  rescue => e
    puts "  [FAIL] 유튜브 에러: #{e.message}"
    exit 1
  end

  # 3. AI 요약 처리 (샘플 1개만 테스트)
  begin
    puts "  - AI 요약 테스트 중..."
    record = Video.last || RssArticle.last
    if record
      AiSummaryJob.new.perform(record.class.name, record.id)
      puts "  [OK] AI 요약 성공 (ID: #{record.id})"
    else
      puts "  [SKIP] 테스트할 데이터가 없습니다."
    end
  rescue => e
    puts "  [FAIL] AI 요약 에러: #{e.message}"
    exit 1
  end
end

test_run
puts "[Verification] 성공: 모든 로직이 에러 없이 작동합니다."
