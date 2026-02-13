
puts "--- Solid Queue Job Summary ---"
begin
  active_jobs = SolidQueue::Job.where(finished_at: nil).count
  failed_jobs = SolidQueue::FailedExecution.count
  puts "Active Jobs: #{active_jobs}"
  puts "Failed Jobs: #{failed_jobs}"

  if failed_jobs > 0
    puts "\n--- Recent Failures ---"
    SolidQueue::FailedExecution.limit(5).each do |f|
      puts "Job ID: #{f.job_id}, Error: #{f.error['message'].slice(0, 100)}..."
    end
  end
rescue => e
  puts "Error accessing SolidQueue: #{e.message}"
end

puts "\n--- Data Refresh Stats ---"
puts "Last RssFeed Refresh: #{RssFeed.maximum(:updated_at) || 'Never'}"
puts "Last Video Refresh: #{Video.maximum(:updated_at) || 'Never'}"

puts "\n--- Recent Articles ---"
RssArticle.order(published_at: :desc).limit(3).each do |a|
  puts "[#{a.published_at}] #{a.title.slice(0, 50)}..."
end

puts "\n--- Recent Videos ---"
Video.order(published_at: :desc).limit(3).each do |v|
  puts "[#{v.published_at}] #{v.title.slice(0, 50)}..."
end
