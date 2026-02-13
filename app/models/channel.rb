class Channel < ApplicationRecord
  attr_accessor :url, :new_category_name
  belongs_to :user, optional: true # 기존 데이터 호환을 위해 일단 optional 추가
  has_many :videos, dependent: :destroy
  belongs_to :category, optional: true
end
