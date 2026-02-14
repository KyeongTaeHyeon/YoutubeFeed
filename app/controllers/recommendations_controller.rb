class RecommendationsController < ApplicationController
  before_action :authenticate_user!

  def index
    @service = PersonalizedRecommendationService.new(current_user)
    @briefing = @service.generate_daily_briefing
    @recommended_videos = Video.where(is_recommended: true).order(published_at: :desc)
    @recommended_articles = RssArticle.where(is_recommended: true).order(published_at: :desc)
  end

  def update_interests
    if current_user.update(interest_keywords: params[:interest_keywords])
      redirect_to recommendations_path, notice: "관심 키워드가 저장되었습니다."
    else
      redirect_to recommendations_path, alert: "저장에 실패했습니다."
    end
  end
end
