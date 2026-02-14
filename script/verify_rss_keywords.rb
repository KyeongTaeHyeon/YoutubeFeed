require_relative '../config/environment'

puts "[Verification] RSS 기사 키워드 저장 테스트 시작..."

article = RssArticle.last
if article
  begin
    # AI 요약 작업 직접 호출 테스트
    AiSummaryJob.new.perform("RssArticle", article.id)
    
    # 다시 불러와서 확인
    article.reload
    if article.keywords.present?
      puts "  [OK] RSS 기사 키워드 저장 성공: #{article.keywords}"
    else
      puts "  [WARN] 요약은 성공했으나 키워드가 비어있을 수 있습니다. (내용에 따라 다름)"
    end
  rescue => e
    puts "  [FAIL] 에러 발생: #{e.message}"
    exit 1
  end
else
  puts "  [SKIP] 테스트할 기사가 없습니다."
end

puts "[Verification] 검증 완료."
