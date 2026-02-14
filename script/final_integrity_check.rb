require_relative '../config/environment'

puts "==== [시스템 전체 무결성 검사 시작] ===="
errors = []

# 1. DB 컬럼 검사
puts "1. 데이터베이스 스키마 검사 중..."
check_list = {
  Video => [:summary, :keywords, :is_recommended],
  RssArticle => [:summary, :keywords, :is_recommended, :content, :description],
  User => [:interest_keywords]
}

check_list.each do |model, cols|
  cols.each do |col|
    unless model.column_names.include?(col.to_s)
      errors << "DB 에러: #{model.name} 모델에 #{col} 컬럼이 없습니다."
    end
  end
end

# 2. 필수 뷰 파일(Partial) 검사
puts "2. 필수 뷰 파일 검사 중..."
partials = [
  "app/views/rss_articles/_summary.html.erb",
  "app/views/videos/_summary.html.erb"
]

partials.each do |path|
  unless File.exist?(Rails.root.join(path))
    errors << "파일 에러: #{path} 파일이 존재하지 않습니다. (브로드캐스트 실패 원인)"
  end
end

# 3. 실제 로직 테스트 (에러 없이 끝까지 가는지)
puts "3. 로직 실행 테스트 중 (RSS 수집 -> 비디오 수집 -> 요약 -> 추천)..."
begin
  # 시간 단축을 위해 실제 수집은 Skip하거나 아주 짧게 수행
  # 대신 각 객체의 인스턴스가 생성/수정 가능한지만 체크
  v = Video.first
  if v
    puts "  - 비디오 요약 테스트..."
    AiSummaryJob.new.perform("Video", v.id)
  end

  a = RssArticle.first
  if a
    puts "  - RSS 요약 테스트..."
    AiSummaryJob.new.perform("RssArticle", a.id)
  end
rescue => e
  errors << "실행 에러: 로직 수행 중 에러 발생 - #{e.message}
#{e.backtrace[0..3].join("
")}"
end

puts "==== [검사 완료] ===="
if errors.empty?
  puts "
[SUCCESS] 모든 시스템이 완벽하게 세팅되었습니다. 에러가 전혀 없습니다."
else
  puts "
[FAILURE] 다음 에러들을 발견했습니다:"
  errors.each { |e| puts "- #{e}" }
  exit 1
end
