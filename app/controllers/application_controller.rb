class ApplicationController < ActionController::Base
  before_action :load_sidebar_channels

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  private

  def load_sidebar_channels
    if current_user
      # 사용자가 구독한 채널들이 속한 모든 카테고리를 가져옵니다.
      @sidebar_categories = Category.joins(:channels)
                                    .where(channels: { user_id: current_user.id })
                                    .distinct
                                    .order(:name)
                                    .includes(:channels) # N+1 문제 방지
      
      # 카테고리가 지정되지 않은 채널들
      @uncategorized_channels = current_user.channels.where(category_id: nil).order(:title)
    else
      @sidebar_categories = []
      @uncategorized_channels = []
    end
  end
end
