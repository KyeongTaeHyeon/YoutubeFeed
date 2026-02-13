class RssFeed < ApplicationRecord
  belongs_to :user, optional: true
  has_many :rss_articles, dependent: :destroy
  has_many :subscriptions, dependent: :destroy
  has_many :users, through: :subscriptions
  
  validates :url, presence: true, uniqueness: true
  validates :title, presence: true
end
