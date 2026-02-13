class RssArticle < ApplicationRecord
  belongs_to :rss_feed
  has_many :comments, dependent: :destroy
  scope :saved, -> { where(is_saved: true) }
  
  validates :url, presence: true, uniqueness: true
  validates :title, presence: true
end
