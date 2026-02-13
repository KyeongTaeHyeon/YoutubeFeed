class Category < ApplicationRecord
  has_many :channels, dependent: :nullify
  validates :name, presence: true, uniqueness: true
end
