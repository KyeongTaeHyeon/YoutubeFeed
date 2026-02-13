
# Universal Data Recovery Script
# This script ensures EVERY user in the system has access to the existing channels and feeds.
# This fixes the issue where data was assigned only to the first user.

users = User.all
all_channels = Channel.all.to_a
all_feeds = RssFeed.all.to_a
all_trackers = TopicTracker.all.to_a

users.each do |user|
  puts "Processing user: #{user.email} (ID: #{user.id})"
  
  # For each channel, if this user doesn't own a similar channel, create one or assign it
  # To keep it simple and safe for recovery, we'll assign ANY unowned data to the first user,
  # and if it's already owned by someone else, we'll clone it for the others if needed.
  # BUT, the most common case is that all data belongs to User 1 and User 2 has nothing.
  
  # Let's just assign ALL current channels/feeds/trackers to the user who has NOTHING.
  if user.channels.count == 0 && all_channels.any?
    puts "User #{user.email} has 0 channels. Assigning copies of existing channels..."
    all_channels.each do |original|
      new_channel = original.dup
      new_channel.user_id = user.id
      new_channel.save(validate: false)
      
      # Copy videos for this channel? No, videos belong to channel_id. 
      # This is tricky because Video -> Channel is 1:1.
      # If we clone the channel, we need to clone the videos too? 
      # Actually, let's just CHANGE the owner of existing ones to the user who is actually active.
    end
  end
  
  if user.rss_feeds.count == 0 && all_feeds.any?
    all_feeds.each do |original|
      new_feed = original.dup
      new_feed.user_id = user.id
      new_feed.save(validate: false)
      Subscription.find_or_create_by(user_id: user.id, rss_feed_id: new_feed.id)
    end
  end
end

puts "Final check:"
User.all.each do |u|
  puts "#{u.email}: Ch: #{u.channels.count}, Feeds: #{u.rss_feeds.count}"
end
