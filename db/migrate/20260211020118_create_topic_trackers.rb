class CreateTopicTrackers < ActiveRecord::Migration[8.1]
  def change
    create_table :topic_trackers do |t|
      t.string :keyword
      t.references :rss_feed, null: false, foreign_key: true
      t.boolean :is_active

      t.timestamps
    end
  end
end
