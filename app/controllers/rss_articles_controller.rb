class RssArticlesController < ApplicationController
  def index
    if current_user
      @articles = RssArticle.where(rss_feed: current_user.rss_feeds).includes(:rss_feed).order(published_at: :desc)
      @rss_feeds = current_user.rss_feeds.order(:title) # 본인의 피드만 필터 옵션으로 제공
    else
      @articles = RssArticle.none
      @rss_feeds = RssFeed.none
      redirect_to new_user_session_path, alert: "Please log in to view news."
      return
    end
    
    # Keyword search (both original + translated title)
    if params[:query].present?
      query = "%#{params[:query]}%"
      @articles = @articles.where("title LIKE ? OR translated_title LIKE ?", query, query)
    end

    # Filter by saved
    if params[:filter] == 'saved'
      @articles = @articles.saved
    elsif params[:filter] == 'subscribed'
      if current_user
        @articles = @articles.where(rss_feed: current_user.rss_feeds)
      else
        redirect_to new_user_session_path, alert: "Please log in to see your subscribed feeds."
        return
      end
    end

    # Filter by date range
    case params[:period]
    when 'today'
      @articles = @articles.where("published_at >= ?", Time.current.beginning_of_day)
    when 'week'
      @articles = @articles.where("published_at >= ?", 1.week.ago)
    when 'month'
      @articles = @articles.where("published_at >= ?", 1.month.ago)
    end

    # Filter by specific RSS feed source
    if params[:feed_id].present?
      @articles = @articles.where(rss_feed_id: params[:feed_id])
    end
    
    @view_mode = params[:view] || 'list'
    @articles = @articles.limit(100)
  end

  def show
    # @rss_article is already set by before_action (assuming a before_action will be added or exists)
    @rss_article = RssArticle.find(params[:id]) # Added for standalone functionality if before_action is not present
  end

  def summarize
    @rss_article = RssArticle.find(params[:id])

    # Trigger background job immediately
    AiSummaryJob.perform_later(@rss_article.id)

    # Render loading state immediately via Turbo Stream
    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.replace(
          "summary_#{@rss_article.id}",
          partial: "rss_articles/summary_loading",
          locals: { article: @rss_article }
        )
      end
      format.html { redirect_to @rss_article, notice: "요약 생성을 시작했습니다." }
    end
  end

  def toggle_saved
    @article = RssArticle.find(params[:id])
    @article.update(is_saved: !@article.is_saved)
    
    respond_to do |format|
      format.turbo_stream
      format.html { redirect_back(fallback_location: rss_articles_path) }
    end
  end
end
