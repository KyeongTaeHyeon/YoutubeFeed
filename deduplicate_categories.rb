# Find duplicates
sub_counts = Category.group(:name).count
sub_counts.each do |name, count|
  next if count <= 1
  puts "Deduplicating #{name} (found #{count})..."
  
  # Keep the first one, delete the rest, reassigning channels if needed
  first = Category.find_by(name: name)
  others = Category.where(name: name).where.not(id: first.id)
  
  others.each do |other|
    # Reassign channels to the first category
    other.channels.update_all(category_id: first.id)
    other.destroy
  end
end
puts "Deduplication complete."
puts "Current Categories: #{Category.pluck(:name).join(', ')}"
