
# Data Recovery Script
# This script assigns all channels, feeds, and topic trackers that have no user_id to the first user.
# If multiple users exist and we don't know who owns what, we'll assign to the first one for now
# so they at least appear in the UI.

first_user = User.order(:id).first

if first_user
  puts "Assigning all orphaned data to: #{first_user.email} (ID: #{first_user.id})"
  
  updated_channels = Channel.where(user_id: nil).update_all(user_id: first_user.id)
  updated_feeds = RssFeed.where(user_id: nil).update_all(user_id: first_user.id)
  updated_trackers = TopicTracker.where(user_id: nil).update_all(user_id: first_user.id)
  
  # Also ensure the user is subscribed to these feeds
  RssFeed.where(user_id: first_user.id).each do |feed|
    Subscription.find_or_create_by(user_id: first_user.id, rss_feed_id: feed.id)
  end

  puts "Recovery Summary:"
  puts "- Channels updated: #{updated_channels}"
  puts "- RSS Feeds updated: #{updated_feeds}"
  puts "- Topic Trackers updated: #{updated_trackers}"
  puts "- Total Users: #{User.count}"
else
  puts "Error: No users found in the database. Cannot assign data."
end
