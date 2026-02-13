class VideoFetchJob < ApplicationJob
  queue_as :default

  def perform
    Rails.logger.info "Starting VideoFetchJob..."
    
    Channel.find_each do |channel|
      Rails.logger.info "Fetching videos for channel: #{channel.title} (#{channel.channel_id})"
      
      begin
        service = YoutubeService.new
        videos = service.fetch_recent_videos(channel.channel_id)
        
        new_count = 0
        videos.each do |v_data|
          video = channel.videos.find_or_initialize_by(video_id: v_data[:video_id])
          if video.new_record?
            video.update(v_data)
            new_count += 1
          end
        end
        Rails.logger.info "  - Added #{new_count} new videos."
        
      rescue StandardError => e
        Rails.logger.error "  - Error fetching videos for #{channel.title}: #{e.message}"
      end
    end
    
    Rails.logger.info "VideoFetchJob completed."
    
    # Schedule next run in 1 hour
    self.class.set(wait: 1.hour).perform_later
  end
end
