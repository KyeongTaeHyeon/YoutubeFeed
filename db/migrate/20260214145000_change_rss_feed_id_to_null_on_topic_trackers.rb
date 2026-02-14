class ChangeRssFeedIdToNullOnTopicTrackers < ActiveRecord::Migration[8.1]
  def change
    change_column_null :topic_trackers, :rss_feed_id, true
  end
end
