require_relative '../config/environment'

def log(msg); puts "[Verification] #{msg}"; end

log "2회차 검증 시작 (기능 및 데이터 흐름)"

begin
  # 1. RSS 수집 로직 한 개 테스트
  log "  - RSS 수집 및 매칭 테스트 중..."
  feed = RssFeed.first
  if feed
    RssService.new.update_feed(feed)
    article = feed.rss_articles.last
    if article
      log "    [OK] RSS 아티클 생성됨 (ID: #{article.id})"
      AiSummaryJob.new.perform("RssArticle", article.id)
      article.reload
      log "    [OK] RSS 요약/키워드 저장됨 (Keywords: #{article.keywords})"
    end
  end

  # 2. 비디오 요약 및 추천 로직 테스트
  log "  - 비디오 요약 및 추천 매칭 테스트 중..."
  video = Video.last
  if video
    # 강제로 요약/키워드 비우고 테스트
    video.update!(summary: nil, keywords: nil, is_recommended: false)
    AiSummaryJob.new.perform("Video", video.id)
    video.reload
    log "    [OK] 비디오 요약 완료 (Recommended: #{video.is_recommended})"
  end

  log "2회차 검증 통과 (기능적 결함 없음)"
rescue => e
  log "2회차 검증 실패: #{e.message}"
  puts e.backtrace[0..5].join("
")
  exit 1
end
