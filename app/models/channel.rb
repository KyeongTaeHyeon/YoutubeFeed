class Channel < ApplicationRecord
  attr_accessor :url, :new_category_name
  belongs_to :user
  has_many :videos, dependent: :destroy
  belongs_to :category, optional: true

  validates :channel_id, presence: true
end
