class PersonalizedRecommendationService
  def initialize(user)
    @user = user
    @youtube_service = YoutubeService.new
  end

  # [진짜 해결책] 구독하지 않은 채널의 영상을 무조건 찾아옴
  def discover_viral_channels
    # 1. 실시간 검색 시도
    keywords = @user.topic_trackers.where(is_active: true).pluck(:keyword).first(3)
    keywords = ["최신 기술", "AI", "뉴스"] if keywords.empty?

    discovered = []
    keywords.each do |keyword|
      results = @youtube_service.search_videos(keyword) rescue []
      results.each do |res|
        # 내가 이미 구독 중인 채널은 절대 제외
        next if @user.channels.exists?(channel_id: res[:channel_id])
        
        discovered << {
          channel_id: res[:channel_id],
          title: res[:channel_title],
          thumbnail_url: res[:channel_thumbnail],
          subscriber_count: res[:subscriber_count],
          viral_score: (res[:view_count].to_f / [res[:subscriber_count].to_f, 1].max).round(2),
          reason: "#{keyword} 분야에서 주목받는 새로운 채널입니다.",
          top_video_title: res[:title]
        }
      end
    end

    # 2. 결과가 부족하면 DB에 있는 비구독 채널 영상 중 성과 좋은 거라도 채움
    if discovered.size < 4
      Video.joins(:channel)
           .where.not(channels: { channel_id: @user.channels.pluck(:channel_id) })
           .order(view_count: :desc).limit(10).each do |v|
        discovered << {
          channel_id: v.channel.channel_id,
          title: v.channel.title,
          thumbnail_url: v.channel.thumbnail_url,
          subscriber_count: v.channel.subscriber_count,
          viral_score: v.viral_score,
          reason: "이미 많은 이들이 주목하고 있는 검증된 채널입니다.",
          top_video_title: v.title
        }
      end
    end

    discovered.uniq { |c| c[:channel_id] }.first(4)
  end

  def subscribed_viral_videos
    Video.joins(:channel).where(channels: { user_id: @user.id })
         .order(view_count: :desc).limit(5)
  end

  def generate_daily_briefing
    "당신을 위한 새로운 정보가 준비되었습니다."
  end
end
