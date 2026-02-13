class RssFeedsController < ApplicationController
  def index
    if current_user
      @rss_feeds = current_user.rss_feeds.order(:title)
    else
      @rss_feeds = RssFeed.none
      redirect_to new_user_session_path, alert: "Please log in to manage feeds."
      return
    end
    @feed = RssFeed.new # For the "Add Feed" form
  end

  def create
    # Normalize URL (simple trim)
    url = feed_params[:url].strip
    
    # Check if feed already exists
    @feed = RssFeed.find_by(url: url)
    
    if @feed
      # Feed exists, just subscribe the user
      if current_user.subscriptions.exists?(rss_feed: @feed)
        redirect_to rss_feeds_path, notice: "You are already subscribed to #{@feed.title}"
      else
        current_user.subscriptions.create(rss_feed: @feed)
        redirect_to rss_feeds_path, notice: "Subscribed to existing feed: #{@feed.title}"
      end
      return
    end

    # Feed does not exist, create new
    @feed = RssFeed.new(feed_params)
    service = RssService.new
    
    # Verify feed validity and fetch title
    fetched_feed = service.fetch_feed(@feed.url)
    if fetched_feed
      @feed.title = fetched_feed.title if @feed.title.blank?
      
      @feed.user = current_user # 소유자 할당
      if @feed.save
        # Auto-subscribe the creator
        current_user.subscriptions.create(rss_feed: @feed)
        
        # Fetch articles immediately
        service.update_feed(@feed)
        redirect_to rss_feeds_path, notice: "RSS Feed added and subscribed: #{@feed.title}"
      else
        redirect_to rss_feeds_path, alert: "Could not save feed: #{@feed.errors.full_messages.join(', ')}"
      end
    else
      redirect_to rss_feeds_path, alert: "Invalid RSS URL or unable to fetch feed."
    end
  rescue StandardError => e
    redirect_to rss_feeds_path, alert: "Error: #{e.message}"
  end

  def fetch_articles
    if params[:id]
      @feed = current_user.rss_feeds.find(params[:id])
      RssService.new.update_feed(@feed)
      flash[:notice] = "Articles updated for #{@feed.title}"
    else
      @feeds = current_user.rss_feeds
      service = RssService.new
      @feeds.each { |f| service.update_feed(f) }
      flash[:notice] = "All subscribed feeds updated."
    end
    redirect_back(fallback_location: rss_feeds_path)
  rescue ActiveRecord::RecordNotFound
    redirect_to rss_feeds_path, alert: "Feed not found or access denied."
  rescue StandardError => e
    redirect_to rss_feeds_path, alert: "Update failed: #{e.message}"
  end

  def destroy
    @feed = current_user.rss_feeds.find(params[:id])
    @feed.destroy
    redirect_to rss_feeds_path, notice: "RSS feed removed."
  end

  private

  def feed_params
    params.require(:rss_feed).permit(:url, :title)
  end
end
