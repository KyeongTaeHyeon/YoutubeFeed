class SyncsController < ApplicationController
  def create
    # Trigger jobs synchronously for immediate feedback
    begin
      # 1. RSS Fetch
      RssFetchJob.new.perform
      
      # 2. Video Fetch
      # We call the logic directly or through job
      Channel.find_each do |channel|
        begin
          service = YoutubeService.new
          videos = service.fetch_recent_videos(channel.channel_id)
          if videos.any?
            videos.each do |v_data|
              video = channel.videos.find_or_initialize_by(video_id: v_data[:video_id])
              video.update(v_data)
            end
            channel.update(last_synced_at: Time.current)
          end
        rescue => e
          Rails.logger.error "Manual sync failed for channel #{channel.id}: #{e.message}"
        end
      end
      
      redirect_back(fallback_location: root_path, notice: "동기화가 완료되었습니다. 최신 데이터를 확인하세요!")
    rescue StandardError => e
      redirect_back(fallback_location: root_path, alert: "동기화 중 오류가 발생했습니다: #{e.message}")
    end
  end
end
