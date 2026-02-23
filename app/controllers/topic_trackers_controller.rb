class TopicTrackersController < ApplicationController
  def index
    if current_user
      @topic_trackers = current_user.topic_trackers.includes(:rss_feed).order(created_at: :desc)
    else
      @topic_trackers = TopicTracker.none
      redirect_to new_user_session_path
      return
    end
  end

  def create
    keyword = params[:keyword]&.strip
    if keyword.blank?
      redirect_to topic_trackers_path, alert: "Keyword cannot be empty."
      return
    end

    # Check if already tracking for THIS user
    if current_user.topic_trackers.exists?(keyword: keyword)
      redirect_to topic_trackers_path, notice: "Already tracking '#{keyword}'."
      return
    end

    # Create RSS feed from Google News (scoped to user)
    rss_url = TopicTracker.google_news_rss_url(keyword)
    rss_feed = current_user.rss_feeds.find_or_create_by(url: rss_url) do |feed|
      feed.title = "Topic: #{keyword}"
      feed.user = current_user
    end

    tracker = current_user.topic_trackers.build(keyword: keyword, rss_feed: rss_feed, is_active: true)
    if tracker.save
      # 키워드가 바뀌었으므로 추천 캐시 초기화
      Rails.cache.delete("viral_videos_discovery_#{current_user.id}")
      Rails.cache.delete("viral_channels_discovery_#{current_user.id}")

      # Fetch articles immediately
      RssService.new.update_feed(rss_feed)
      redirect_to topic_trackers_path, notice: "Now tracking '#{keyword}'. Articles are being fetched."
    else
      redirect_to topic_trackers_path, alert: tracker.errors.full_messages.join(", ")
    end
  end

  def destroy
    tracker = TopicTracker.find(params[:id])
    tracker.destroy
    # 키워드 삭제 시 캐시 초기화
    Rails.cache.delete("viral_videos_discovery_#{current_user.id}")
    Rails.cache.delete("viral_channels_discovery_#{current_user.id}")
    redirect_to topic_trackers_path, notice: "Stopped tracking '#{tracker.keyword}'."
  end
end
