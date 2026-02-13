class AiSummaryJob < ApplicationJob
  queue_as :default

  def perform(rss_article_id)
    article = RssArticle.find_by(id: rss_article_id)
    return unless article

    # Skip if already summarized or no content to summarize
    return if article.summary.present?
    
    # Text to summarize: Content > Description > Title
    text = article.content.presence || article.description.presence
    return unless text

    summary = AiSummaryService.summarize(text)
    
    if summary && !summary.include?("오류")
      article.update(summary: summary)
      
      # Broadcast change via Turbo Stream
      Turbo::StreamsChannel.broadcast_replace_to(
        "rss_articles",
        target: "summary_#{article.id}",
        partial: "rss_articles/summary",
        locals: { article: article }
      )
    end
  end
end
