class AddIsRecommendedToContent < ActiveRecord::Migration[8.1]
  def change
    add_column :videos, :is_recommended, :boolean, default: false
    add_column :rss_articles, :is_recommended, :boolean, default: false
  end
end
