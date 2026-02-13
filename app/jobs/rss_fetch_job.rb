class RssFetchJob < ApplicationJob
  queue_as :default

  def perform(*args)
    Rails.logger.info "Starting scheduled RSS fetch job..."
    
    feeds = RssFeed.all
    service = RssService.new
    
    feeds.each do |feed|
      Rails.logger.info "Fetching feed: #{feed.title} (#{feed.url})"
      begin
        service.update_feed(feed)
      rescue StandardError => e
        Rails.logger.error "Failed to update feed #{feed.id}: #{e.message}"
      end
    end
    
    Rails.logger.info "RSS fetch job completed."
  end
end
