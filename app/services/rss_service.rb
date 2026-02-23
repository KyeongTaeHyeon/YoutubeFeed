require 'feedjira'
require 'httparty'

class RssService
  def fetch_feed(url)
    xml = HTTParty.get(url).body
    Feedjira.parse(xml)
  rescue StandardError => e
    Rails.logger.error "Failed to fetch RSS feed: #{url} - #{e.message}"
    nil
  end

  def update_feed(rss_feed)
    feed = fetch_feed(rss_feed.url)
    return unless feed

    # Update feed title if missing or changed (optional)
    rss_feed.update(title: feed.title) if rss_feed.title.blank?

    feed.entries.each do |entry|
      begin
        # Deduplicate by URL
        next if RssArticle.exists?(url: entry.url)

        # Noise Filtering (Exclude unwanted keywords)
        # You can expand this list based on user feedback
        noise_keywords = ["Ad", "Event", "Sponsor", "Promotion", "Advertisement", "Partner", "광고", "이벤트", "모집", "PR"]
        if noise_keywords.any? { |kw| entry.title.include?(kw) }
          Rails.logger.info "Skipped noise article: #{entry.title}"
          next
        end

        translated_title = TranslationService.translate(entry.title)

        # Log published info if needed for debugging the comparison error
        pub_time = entry.published
        if pub_time.is_a?(Integer)
          Rails.logger.warn "RSS Entry has Integer for published: #{pub_time}. Converting to Time."
          pub_time = Time.at(pub_time)
        elsif pub_time.blank?
          pub_time = Time.current
        end

        article = RssArticle.create!(
          rss_feed: rss_feed,
          title: entry.title,
          translated_title: translated_title,
          url: entry.url,
          summary: nil, # Will be populated by AI
          content: entry.content || entry.summary, # Save full content if available, else summary
          description: entry.summary, # Save summary as description
          published_at: pub_time,
          is_saved: false # Explicitly set default
        )
        
        # Trigger Auto-Summarization in background
        AiSummaryJob.perform_later("RssArticle", article.id) if article.persisted?
      rescue => e
        Rails.logger.error "Error processing RSS entry: #{e.message}"
        Rails.logger.error "Entry details: title=#{entry.title}, url=#{entry.url}, published=#{entry.published.inspect}"
        next
      end
    end
    
    rss_feed.touch(:last_fetched_at)
  end
end
