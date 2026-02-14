require_relative '../config/environment'

def log(msg); puts "[Verify-2] #{msg}"; end

log "2회차 검증 (재시도): DB 스키마 및 추천 매칭 정밀 검사"

# 1. DB 컬럼 확인
[Video, RssArticle].each do |model|
  [:summary, :keywords, :is_recommended].each do |col|
    unless model.column_names.include?(col.to_s)
      puts "[FAIL] #{model.name} has no #{col}"
      exit 1
    end
  end
end

# 2. 매칭 로직 재테스트
begin
  user = User.first || User.create!(email: "admin@youtube.feed", password: "password123!")
  user.topic_trackers.where(keyword: "검증키워드").first_or_create!(is_active: true)
  
  test_record = Video.new(title: "검증키워드가 포함된 영상", summary: "내용입니다.")
  matched = PersonalizedRecommendationService.match_user_interests(user, test_record)
  
  if matched
    log "  - 추천 매칭 로직: OK"
  else
    puts "[FAIL] 매칭 실패"
    exit 1
  end
rescue => e
  puts "[ERROR] #{e.message}"
  exit 1
end

log "2회차 검증 통과 완료"
