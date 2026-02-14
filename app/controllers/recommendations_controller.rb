class RecommendationsController < ApplicationController
  before_action :authenticate_user!

  def index
    @service = PersonalizedRecommendationService.new(current_user)
    @briefing = @service.generate_daily_briefing
  end
end
