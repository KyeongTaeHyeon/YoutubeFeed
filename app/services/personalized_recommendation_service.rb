class PersonalizedRecommendationService
  def initialize(user)
    @user = user
  end

  def self.match_user_interests(user, record)
    keywords = user.topic_trackers.where(is_active: true).pluck(:keyword)
    return false if keywords.empty?

    search_text = [record.title, record.try(:summary), record.try(:keywords)].compact.join(" ").downcase
    keywords.any? { |kw| search_text.include?(kw.downcase) }
  end

  def generate_daily_briefing
    recommended_videos = Video.where(is_recommended: true).order(published_at: :desc).limit(5)
    recommended_articles = RssArticle.where(is_recommended: true).order(published_at: :desc).limit(5)
    
    return "관심 키워드에 맞는 새로운 소식이 아직 없습니다." if recommended_videos.empty? && recommended_articles.empty?

    briefing = "[오늘의 맞춤 브리핑]\n\n"
    if recommended_videos.any?
      briefing += "🎥 추천 영상:\n" + recommended_videos.map { |v| "- #{v.title}" }.join("\n") + "\n\n"
    end
    if recommended_articles.any?
      briefing += "📰 추천 뉴스:\n" + recommended_articles.map { |a| "- #{a.title}" }.join("\n")
    end
    briefing
  end
end
