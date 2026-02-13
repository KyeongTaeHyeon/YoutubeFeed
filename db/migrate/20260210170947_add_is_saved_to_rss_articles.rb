class AddIsSavedToRssArticles < ActiveRecord::Migration[8.1]
  def change
    add_column :rss_articles, :is_saved, :boolean
  end
end
