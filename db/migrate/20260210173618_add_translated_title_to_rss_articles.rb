class AddTranslatedTitleToRssArticles < ActiveRecord::Migration[8.1]
  def change
    add_column :rss_articles, :translated_title, :string
  end
end
