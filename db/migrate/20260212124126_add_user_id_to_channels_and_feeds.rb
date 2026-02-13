class AddUserIdToChannelsAndFeeds < ActiveRecord::Migration[8.1]
  def change
    add_reference :channels, :user, null: true, foreign_key: true
    add_reference :rss_feeds, :user, null: true, foreign_key: true
    add_reference :topic_trackers, :user, null: true, foreign_key: true
  end
end
