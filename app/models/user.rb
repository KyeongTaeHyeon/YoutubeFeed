class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_many :subscriptions, dependent: :destroy
  has_many :rss_feeds, dependent: :destroy
  has_many :channels, dependent: :destroy
  has_many :topic_trackers, dependent: :destroy
end
