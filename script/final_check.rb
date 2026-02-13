
u = User.find_by(email: 'simple@naver.com')
if u
  puts "User: #{u.email} (ID: #{u.id})"
  puts "Channels: #{u.channels.count}"
  u.channels.each do |c|
    puts " - Channel: #{c.title} (ID: #{c.id}), Videos: #{c.videos.count}"
  end
  
  puts "\nSidebar Check (Simulating ApplicationController):"
  sidebar_categories = Category.joins(:channels).where(channels: { user_id: u.id }).distinct
  puts "Sidebar Categories: #{sidebar_categories.map(&:name).join(', ')}"
  uncategorized = u.channels.where(category_id: nil)
  puts "Uncategorized Channels: #{uncategorized.map(&:title).join(', ')}"
else
  puts "User not found!"
end
