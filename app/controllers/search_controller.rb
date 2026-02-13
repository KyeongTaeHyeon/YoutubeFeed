class SearchController < ApplicationController
  def index
    query = params[:q]
    @videos = Video.none
    @articles = RssArticle.none
    return if query.blank?

    wildcard_query = "%#{query}%"
    
    @videos = Video.where("title LIKE ? OR description LIKE ?", wildcard_query, wildcard_query)
                   .order(published_at: :desc)
                   .limit(20)
                   
    @articles = RssArticle.where("title LIKE ?", wildcard_query)
                          .order(published_at: :desc)
                          .limit(20)
  end
end
