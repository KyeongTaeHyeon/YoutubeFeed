require_relative '../config/environment'

def log(msg); puts "[Master Verify] #{msg}"; end

def run_integrity_check
  errors = []
  
  # 1. 스키마 확인
  log "스키마 무결성 체크 중..."
  check_list = {
    Video => [:summary, :keywords, :is_recommended, :view_count],
    Channel => [:subscriber_count],
    RssArticle => [:summary, :keywords, :is_recommended],
    User => [:interest_keywords],
    TopicTracker => [:keyword, :is_active]
  }
  check_list.each do |model, cols|
    cols.each do |col|
      errors << "MISSING: #{model.name}##{col}" unless model.column_names.include?(col.to_s)
    end
  end

  # 2. 서비스 로직 체크
  log "서비스 로직(추천/분석) 체크 중..."
  user = User.first || User.create!(email: "verify@system.ai", password: "password123!")
  service = PersonalizedRecommendationService.new(user)
  
  begin
    # 추천 로직 실행
    service.viral_videos
    # AI 요약 서비스 초기화 확인
    AiSummaryService.summarize_video("테스트", "테스트")
  rescue => e
    errors << "LOGIC ERROR: #{e.message}"
  end

  # 3. 뷰 파일 체크
  log "필수 UI 파셜 체크 중..."
  ["app/views/videos/_summary.html.erb", "app/views/rss_articles/_summary.html.erb"].each do |f|
    errors << "MISSING FILE: #{f}" unless File.exist?(f)
  end

  if errors.empty?
    log "[OK] 모든 시스템 정상"
    return true
  else
    log "[FAIL] 오류 발견!"
    errors.each { |e| puts "  - #{e}" }
    return false
  end
end

3.times do |i|
  puts "
--- #{i+1}회차 전수 검증 시작 ---"
  exit 1 unless run_integrity_check
end

puts "
[SUCCESS] 3회 연속 전수 검증을 모두 통과했습니다."
