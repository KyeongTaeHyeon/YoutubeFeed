class AddDetailsToRssArticles < ActiveRecord::Migration[8.0]
  def change
    add_column :rss_articles, :summary, :text
    add_column :rss_articles, :content, :text
    add_column :rss_articles, :description, :text
  end
end
