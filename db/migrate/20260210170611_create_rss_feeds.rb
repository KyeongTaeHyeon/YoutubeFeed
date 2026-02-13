class CreateRssFeeds < ActiveRecord::Migration[8.1]
  def change
    create_table :rss_feeds do |t|
      t.string :title
      t.string :url
      t.datetime :last_fetched_at

      t.timestamps
    end
    add_index :rss_feeds, :url
  end
end
