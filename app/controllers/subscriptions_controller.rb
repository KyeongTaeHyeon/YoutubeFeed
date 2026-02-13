class SubscriptionsController < ApplicationController
  before_action :authenticate_user!

  def create
    @rss_feed = RssFeed.find(params[:rss_feed_id])
    current_user.subscriptions.create(rss_feed: @rss_feed)
    
    respond_to do |format|
      format.turbo_stream
      format.html { redirect_back fallback_location: rss_feeds_path, notice: "Subscribed to #{@rss_feed.title}" }
    end
  end

  def destroy
    @subscription = current_user.subscriptions.find_by(rss_feed_id: params[:id])
    @rss_feed = @subscription.rss_feed
    @subscription.destroy

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_back fallback_location: rss_feeds_path, notice: "Unsubscribed from #{@rss_feed.title}" }
    end
  end
end
