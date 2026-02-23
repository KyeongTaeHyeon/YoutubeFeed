class PersonalizedRecommendationService
  def initialize(user)
    @user = user
    @youtube_service = YoutubeService.new
  end

  # [진짜 해결책] 유튜브 API를 통해서만 실시간으로 '구독하지 않은' 떡상 채널을 찾아옴
  def discover_viral_channels
    # 할당량 절약을 위해 12시간 동안 결과를 캐싱
    cache_key = "viral_channels_discovery_#{@user.id}"
    cached_results = Rails.cache.read(cache_key)
    return cached_results if cached_results.present?

    # 실시간 검색 시도 (사용자 키워드 기반)
    trackers = @user.topic_trackers.where(is_active: true)
    
    # 키워드가 없으면 한국 유튜브 인기 트렌드 키워드 사용
    keywords = if trackers.any?
      trackers.pluck(:keyword).sample(3)
    else
      ["인기 급상승", "최신 뉴스", "IT 트렌드", "경제 뉴스"].sample(3)
    end

    discovered = []
    keywords.each do |keyword|
      next if YoutubeService.quota_exceeded?
      # YoutubeService#search_videos는 실시간 API 호출임
      results = @youtube_service.search_videos(keyword, max_results: 20) rescue []
      results.each do |res|
        # 내가 이미 구독 중인 채널은 '절대' 제외
        next if @user.channels.exists?(channel_id: res[:channel_id])
        
        # 떡상 지수 계산 (조회수 / 구독자수)
        v_score = (res[:view_count].to_f / [res[:subscriber_count].to_f, 1].max).round(2)
        
        discovered << {
          channel_id: res[:channel_id],
          title: res[:channel_title],
          thumbnail_url: res[:channel_thumbnail],
          subscriber_count: res[:subscriber_count],
          viral_score: v_score,
          reason: "'#{keyword}' 실시간 검색에서 발굴되었습니다.",
          top_video_title: res[:title]
        }
      end
    end

    # DB 폴백 제거: 오직 유튜브 API 결과만 신선하게 보여줌
    final_channels = discovered.uniq { |c| c[:channel_id] }.sort_by { |c| -c[:viral_score] }.first(4)
    
    # 결과 저장 (12시간)
    Rails.cache.write(cache_key, final_channels, expires_in: 12.hours) if final_channels.any?
    final_channels
  end

  def subscribed_viral_videos
    Video.joins(:channel).where(channels: { user_id: @user.id })
         .order(view_count: :desc).limit(5)
  end

  # 실시간 유튜브 API 기반 떡상 영상 발굴 (키워드 상관없이 유튜브 전체 트렌드 포함)
  def discover_new_viral_videos
    # 할당량 절약을 위해 6시간 동안 결과를 캐싱
    cache_key = "viral_videos_discovery_#{@user.id}"
    cached_results = Rails.cache.read(cache_key)
    return cached_results if cached_results.present?

    # 1. 사용자 키워드 기반 (취향 존중)
    trackers = @user.topic_trackers.where(is_active: true)
    user_keywords = trackers.any? ? trackers.pluck(:keyword).sample(2) : []
    
    # 2. 주제 무관 전체 트렌드 기반 (진짜 떡상 발굴용)
    # '인기 급상승', '실시간 이슈' 등 광범위한 키워드로 전체 트렌드 탐색
    general_keywords = ["인기 급상승", "실시간 이슈", "Trending Now", "Viral News"]
    
    search_pool = (user_keywords + general_keywords).uniq
    videos = []

    search_pool.each do |keyword|
      next if YoutubeService.quota_exceeded?
      # 실시간 유튜브 검색 (최근 1개월, 연관성 순)
      results = @youtube_service.search_videos(keyword, max_results: 20) rescue []
      results.each do |res|
        # 구독 중인 채널 영상은 제외 (새로운 것만 보여줌)
        next if @user.channels.exists?(channel_id: res[:channel_id])
        
        # 떡상 지수 계산 (조회수 / 구독자수)
        # 구독자가 0인 경우를 대비해 최소 1로 설정
        viral_score = (res[:view_count].to_f / [res[:subscriber_count].to_f, 1].max).round(2)
        
        # 떡상 지수가 일정 수준(예: 0.5배 이상)인 것들만 1차 후보군
        next if viral_score < 0.5

        videos << {
          channel_id: res[:channel_id],
          channel_title: res[:channel_title],
          channel_thumbnail: res[:channel_thumbnail],
          subscriber_count: res[:subscriber_count],
          title: res[:title],
          view_count: res[:view_count],
          viral_score: viral_score,
          discovery_reason: keyword
        }
      end
    end

    # 떡상 지수(가성비) 순으로 정렬하여 가장 파괴력 있는 영상 6개 반환
    final_videos = videos.sort_by { |v| -v[:viral_score] }.uniq { |v| v[:channel_id] }.first(6)
    
    # 결과가 있으면 6시간 동안 저장하여 API 호출 최소화
    Rails.cache.write(cache_key, final_videos, expires_in: 6.hours) if final_videos.any?
    final_videos
  end

  def generate_daily_briefing
    if YoutubeService.quota_exceeded?
      return "유튜브 API 할당량이 소진되어 실시간 분석이 일시적으로 제한되었습니다. 기존에 수집된 정보를 바탕으로 브리핑을 준비 중입니다."
    end

    # 최근 추천된 영상과 기사 요약을 모아서 브리핑 생성
    v_summaries = Video.where(is_recommended: true).order(created_at: :desc).limit(3).pluck(:summary).compact
    a_summaries = RssArticle.where(is_recommended: true).order(created_at: :desc).limit(3).pluck(:summary).compact
    
    all_texts = (v_summaries + a_summaries).join("\n\n")
    
    if all_texts.blank?
      return "오늘의 새로운 소식을 분석 중입니다. 관심 키워드에 맞는 영상이 수집되면 이곳에 AI 브리핑이 표시됩니다."
    end

    prompt = <<~PROMPT
      다음은 오늘 수집된 주요 뉴스 및 영상의 요약들입니다.
      이 내용들을 바탕으로 사용자에게 친절하고 전문적인 '오늘의 브리핑'을 3~5문장으로 작성해주세요.
      문체는 "~입니다" 체를 사용하고, 가장 중요한 트렌드가 무엇인지 언급해주세요.

      내용들:
      #{all_texts}
    PROMPT

    result = AiSummaryService.send(:generate_json_summary, prompt)
    result[:summary] if result
  end

  def suggested_keywords
    # 유튜브 인기 급상승 기반 키워드 + AI 추천 트렌드 키워드
    trending = @youtube_service.fetch_trending_keywords rescue []
    default_trends = ["DeepSeek", "AI 에이전트", "엔비디아", "금리 전망", "로보택시"]
    
    (trending + default_trends).uniq.first(10)
  end

  def self.match_user_interests(user, record)
    return false unless user && record

    # 레코드의 키워드와 제목에서 관심사 추출
    record_keywords = record.respond_to?(:keywords) ? record.keywords.to_s.split(',').map(&:strip) : []
    search_text = "#{record.title} #{record_keywords.join(' ')}"

    user.topic_trackers.where(is_active: true).any? do |tracker|
      search_text.downcase.include?(tracker.keyword.downcase)
    end
  end
end
