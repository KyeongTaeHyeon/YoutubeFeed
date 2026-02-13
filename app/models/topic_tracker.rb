class TopicTracker < ApplicationRecord
  belongs_to :user, optional: true
  belongs_to :rss_feed, optional: true

  validates :keyword, presence: true, uniqueness: true

  # Generate a Google News RSS URL from the keyword
  def self.google_news_rss_url(keyword)
    encoded = CGI.escape(keyword)
    "https://news.google.com/rss/search?q=#{encoded}&hl=en-US&gl=US&ceid=US:en"
  end
end
