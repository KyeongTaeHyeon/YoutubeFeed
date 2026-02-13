class Comment < ApplicationRecord
  belongs_to :rss_article

  validates :body, presence: true
  validates :author, presence: true

  default_scope { order(created_at: :desc) }
end
