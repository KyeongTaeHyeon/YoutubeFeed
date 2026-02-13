class NewslettersController < ApplicationController
  def preview
    @articles = RssArticle.where(is_saved: true).order(published_at: :desc).limit(20)
  end

  def send_newsletter
    @articles = RssArticle.where(is_saved: true).order(published_at: :desc).limit(20)
    
    if params[:email].blank?
      redirect_to newsletter_preview_path, alert: "Email address is required."
      return
    end

    NewsletterMailer.weekly_digest(params[:email], @articles).deliver_now
    redirect_to newsletter_preview_path, notice: "Newsletter sent to #{params[:email]}!"
  rescue => e
    redirect_to newsletter_preview_path, alert: "Failed to send: #{e.message}"
  end
end
