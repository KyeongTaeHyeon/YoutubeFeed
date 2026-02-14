require_relative '../config/environment'

def log(msg); puts "[Verification] #{msg}"; end

log "1회차 검증 시작 (구조 및 파일 무결성)"
errors = []

# 1. DB 컬럼 전수 조사
models_to_check = {
  Video => [:id, :channel_id, :video_id, :title, :summary, :keywords, :is_recommended],
  RssArticle => [:id, :rss_feed_id, :title, :summary, :keywords, :is_recommended, :content],
  User => [:id, :email, :interest_keywords],
  TopicTracker => [:id, :user_id, :keyword, :is_active]
}

models_to_check.each do |model, cols|
  cols.each do |col|
    unless model.column_names.include?(col.to_s)
      errors << "MISSING COLUMN: #{model.name} 모델에 #{col} 컬럼이 없습니다."
    end
  end
end

# 2. 필수 뷰 파일 확인
required_files = [
  "app/views/rss_articles/_summary.html.erb",
  "app/views/videos/_summary.html.erb",
  "app/services/ai_summary_service.rb",
  "app/services/personalized_recommendation_service.rb",
  "lib/tasks/win_jobs.rake",
  "dev.bat"
]

required_files.each do |file|
  unless File.exist?(Rails.root.join(file))
    errors << "MISSING FILE: #{file} 파일이 없습니다."
  end
end

if errors.empty?
  log "1회차 검증 통과 (구조적 결함 없음)"
else
  log "1회차 검증 실패"
  errors.each { |e| puts "  - #{e}" }
  exit 1
end
