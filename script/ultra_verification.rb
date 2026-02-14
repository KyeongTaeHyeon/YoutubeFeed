require_relative '../config/environment'

def log(msg); puts "[Ultra-Verify] #{msg}"; end

def run_actual_test
  # 1. 테스트 대상 선정
  video = Video.where.not(description: [nil, ""]).last
  article = RssArticle.where.not(description: [nil, ""]).last
  
  if video.nil? || article.nil?
    log "테스트할 데이터가 부족합니다. 수집을 먼저 시도합니다."
    RssFetchJob.new.perform
    VideoFetchJob.new.perform
    video = Video.last
    article = RssArticle.last
  end

  # 2. 기존 데이터 초기화 (확실한 검증을 위해)
  [video, article].each { |r| r.update!(summary: nil, keywords: nil) }

  # 3. 실제 AI 요약 실행
  log "비디오(ID: #{video.id}) 요약 시도 중..."
  AiSummaryJob.new.perform("Video", video.id)
  
  log "RSS기사(ID: #{article.id}) 요약 시도 중..."
  AiSummaryJob.new.perform("RssArticle", article.id)

  # 4. DB 내용 직접 대조 (내용물이 '오류'나 '지연'인지 확인)
  video.reload
  article.reload

  results = []
  [video, article].each do |r|
    content = r.summary.to_s
    if content.blank? || content.include?("오류") || content.include?("지연") || content.include?("초과")
      results << "[FAIL] #{r.class.name}(ID: #{r.id}) 내용 결함: #{content[0..30]}..."
    else
      results << "[SUCCESS] #{r.class.name}(ID: #{r.id}) 요약 성공: #{content[0..40]}..."
    end
  end

  if results.all? { |res| res.include?("[SUCCESS]") }
    results.each { |res| log res }
    return true
  else
    results.each { |res| log res }
    return false
  end
end

3.times do |i|
  puts "
--- [#{i+1}/3회차] 실제 데이터 요약 검증 시작 ---"
  unless run_actual_test
    puts "
[!!!] #{i+1}회차 검증 실패. 다시 수정이 필요합니다."
    exit 1
  end
  # 할당량 보호를 위해 회차 사이 3초 대기
  sleep 3
end

puts "
[FINAL SUCCESS] 3회 연속 실제 데이터 요약 및 저장을 확인했습니다."
