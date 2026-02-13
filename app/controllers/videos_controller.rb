class VideosController < ApplicationController
  def index
    if current_user
      @videos = Video.joins(:channel).where(channels: { user_id: current_user.id }).includes(:channel).order(published_at: :desc)
      @videos = @videos.where(channel_id: params[:channel_id]) if params[:channel_id].present?
      @videos = @videos.joins(:channel).where(channels: { category_id: params[:category_id] }) if params[:category_id].present?
      @videos = @videos.limit(50)
      
      video_sync = current_user.channels.maximum(:last_synced_at)
      article_sync = current_user.rss_feeds.maximum(:last_fetched_at)
      @last_sync = [video_sync, article_sync].compact.max
    else
      @videos = Video.none
      redirect_to new_user_session_path, alert: "Please log in to see your video feed."
      return
    end
  end

  def show
    @video = Video.find(params[:id])
  end
end
