class ApplicationController < ActionController::Base
  before_action :load_sidebar_channels

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  private

  def load_sidebar_channels
    if current_user
      @sidebar_categories = Category.joins(:channels).where(channels: { user_id: current_user.id }).distinct.order(:name)
      @uncategorized_channels = current_user.channels.where(category_id: nil).order(:title)
    else
      @sidebar_categories = []
      @uncategorized_channels = []
    end
  end
end
