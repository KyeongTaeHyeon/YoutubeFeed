class CreateRssArticles < ActiveRecord::Migration[8.1]
  def change
    create_table :rss_articles do |t|
      t.string :title
      t.string :url
      t.datetime :published_at
      t.references :rss_feed, null: false, foreign_key: true

      t.timestamps
    end
    add_index :rss_articles, :url
  end
end
