class AddKeywordsToRssArticles < ActiveRecord::Migration[8.1]
  def change
    add_column :rss_articles, :keywords, :string
  end
end
