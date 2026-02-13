class CommentsController < ApplicationController
  def create
    @article = RssArticle.find(params[:rss_article_id])
    @comment = @article.comments.build(comment_params)
    
    if @comment.save
      redirect_to rss_article_comments_path(@article), notice: "Comment added."
    else
      redirect_to rss_article_comments_path(@article), alert: @comment.errors.full_messages.join(", ")
    end
  end

  def index
    @article = RssArticle.find(params[:rss_article_id])
    @comments = @article.comments
    @comment = Comment.new
  end

  def destroy
    @article = RssArticle.find(params[:rss_article_id])
    @comment = @article.comments.find(params[:id])
    @comment.destroy
    redirect_to rss_article_comments_path(@article), notice: "Comment deleted."
  end

  private

  def comment_params
    params.require(:comment).permit(:author, :body)
  end
end
