
# Final Consolidation Script
# Target the active user (simple@naver.com)

active_user = User.find_by(email: 'simple@naver.com')
test_user = User.find_by(email: 'test@example.com')

if active_user
  puts "Moving all data to active user: #{active_user.email}"
  
  # 1. First, delete the 'clones' we created in the previous step to avoid confusion
  # (Clones likely have higher IDs and no videos)
  # Actually, let's just find channels that HAVE videos and give them to the active user.
  Channel.all.each do |channel|
    if channel.videos.any?
      puts "Giving channel with videos '#{channel.title}' to #{active_user.email}"
      channel.update(user_id: active_user.id)
    else
      # If it's a clone with no videos and duplicate title, delete it
      if Channel.where(title: channel.title).count > 1
         channel.destroy
      else
         channel.update(user_id: active_user.id)
      end
    end
  end
  
  # 2. Same for RSS Feeds
  RssFeed.all.each do |feed|
     feed.update(user_id: active_user.id)
     Subscription.find_or_create_by(user_id: active_user.id, rss_feed_id: feed.id)
  end
  
  # 3. Same for Trackers
  TopicTracker.all.update_all(user_id: active_user.id)

  puts "Final Check for #{active_user.email}:"
  puts "- Channels: #{active_user.channels.count}"
  puts "- Feeds: #{active_user.rss_feeds.count}"
  puts "- Trackers: #{active_user.topic_trackers.count}"
else
  puts "Error: Active user simple@naver.com not found."
end
