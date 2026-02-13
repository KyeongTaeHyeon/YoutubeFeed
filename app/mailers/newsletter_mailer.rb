class NewsletterMailer < ApplicationMailer
  default from: "newsletter@youtubefeed.app"

  def weekly_digest(email, articles)
    @articles = articles
    mail(to: email, subject: "Your Weekly News Digest — #{Date.today.strftime('%B %d, %Y')}")
  end
end
