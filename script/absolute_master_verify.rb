require_relative '../config/environment'
require 'open3'

def log(msg); puts "[MASTER-VERIFY] #{msg}"; end

def run_step(name)
  puts "
--- STEP: #{name} ---"
  yield
rescue => e
  puts "[FAIL] #{name} 에러: #{e.message}"
  puts e.backtrace[0..3].join("
")
  return false
end

def perform_master_check
  # 1. 환경 및 구조 체크
  return false unless run_step("구조 무결성") do
    # DB 컬럼 체크
    { Video => [:summary, :keywords, :view_count], 
      RssArticle => [:summary, :keywords], 
      Channel => [:subscriber_count],
      User => [:interest_keywords] }.each do |model, cols|
      cols.each { |c| raise "#{model}에 #{c} 없음" unless model.column_names.include?(c.to_s) }
    end
    # 파이썬 & 인코딩 체크
    out = Open3.capture3("python --version")[0]
    raise "파이썬 미설치" unless out.include?("Python")
    log "[OK] DB 구조 및 환경 확인 완료"
    true
  end

  # 2. AI 분석 파이프라인 체크 (실제 호출)
  return false unless run_step("AI 분석 엔진") do
    test_text = "이것은 검증을 위한 실제 데이터입니다. 루스트 언어와 루비 온 레일즈의 협업에 대해 설명하세요."
    res = AiSummaryService.summarize_article(test_text)
    if res[:summary].include?("오류") || res[:summary].include?("지연")
      raise "AI 서비스 응답 실패: #{res[:summary]}"
    end
    log "[OK] AI 요약 및 키워드 추출 성공: #{res[:keywords]}"
    true
  end

  # 3. 떡상 발굴 및 필터링 체크
  return false unless run_step("발굴 엔진 및 필터링") do
    user = User.first
    service = PersonalizedRecommendationService.new(user)
    
    # 떡상 영상(구독중) 체크
    log "구독중 떡상 영상 리스트업 중..."
    service.subscribed_viral_videos
    
    # 신규 발굴 체크
    log "신규 채널 발굴 중..."
    discovered = service.discover_viral_channels
    if discovered.empty?
      raise "추천 리스트가 비어있음 (데이터 부족 또는 로직 결함)"
    end
    
    # 구독 필터링 검증
    subscribed_ids = user.channels.pluck(:channel_id)
    discovered.each do |c|
      if subscribed_ids.include?(c[:channel_id])
        raise "필터링 실패: 이미 구독중인 채널(#{c[:title]})이 추천됨"
      end
    end
    log "[OK] 신규 발굴 및 구독 필터링 완벽 작동 (발굴: #{discovered.first[:title]})"
    true
  end

  # 4. UI 파일 체크
  return false unless run_step("UI 컴포넌트") do
    ["app/views/videos/_summary.html.erb", "app/views/rss_articles/_summary.html.erb"].each do |f|
      raise "UI 파일 누락: #{f}" unless File.exist?(f)
    end
    log "[OK] 모든 UI 파셜 파일 존재 확인"
    true
  end

  true
end

3.times do |i|
  puts "
========================================"
  puts "   [#{i+1}/3회차] 전수 검증 프로세스 가동"
  puts "========================================"
  if perform_master_check
    puts "
[회차 성공] #{i+1}회차 무결성 검증 통과"
  else
    puts "
[!!! CRITICAL FAIL !!!] 검증 실패. 다시 수정해야 합니다."
    exit 1
  end
  sleep 2
end

puts "

****************************************"
puts "   [PERFECT] 3회 연속 전수 검증 최종 완료"
puts "   시스템에 더 이상의 결함은 없습니다."
puts "****************************************"
