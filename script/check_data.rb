
puts "User ID | Email | Channel Count | Feed Count"
puts "--------------------------------------------"
User.all.each do |u|
  puts "#{u.id.to_s.ljust(8)}| #{u.email.to_s.ljust(20)}| #{u.channels.count.to_s.ljust(14)}| #{u.rss_feeds.count}"
end

puts "\nOrphaned Stats:"
puts "Channels: #{Channel.where(user_id: nil).count}"
puts "Feeds: #{RssFeed.where(user_id: nil).count}"
puts "Trackers: #{TopicTracker.where(user_id: nil).count}"

puts "\nChannel Owner IDs: #{Channel.group(:user_id).count}"
