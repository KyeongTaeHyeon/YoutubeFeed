class VideosController < ApplicationController
  def index
    if current_user
      @videos = Video.joins(:channel).where(channels: { user_id: current_user.id }).includes(:channel).order(published_at: :desc)
      @videos = @videos.where(channel_id: params[:channel_id]) if params[:channel_id].present?
      @videos = @videos.joins(:channel).where(channels: { category_id: params[:category_id] }) if params[:category_id].present?
      @videos = @videos.limit(50)
      
      video_sync = current_user.channels.maximum(:last_synced_at)
      article_sync = current_user.rss_feeds.maximum(:last_fetched_at)
      @last_sync = [video_sync, article_sync].compact.max
    else
      @videos = Video.none
      redirect_to new_user_session_path, alert: "Please log in to see your video feed."
      return
    end
  end

  def show
    @video = Video.find(params[:id])
  end

  def summarize
    @video = Video.find(params[:id])
    
    # 1. 유튜브 자막 가져오기
    yt_service = YoutubeService.new
    transcript = yt_service.fetch_video_transcript(@video.video_id)
    
    if transcript
      # 2. 자막을 바탕으로 AI 요약 생성
      summary = AiSummaryService.summarize_video(transcript, @video.title)
      @video.update(description: summary) # 기존 description을 요약본으로 업데이트하거나 필드를 따로 두는 것이 좋으나, 우선 description 활용
      
      redirect_to video_path(@video), notice: "자막 분석 요약이 완료되었습니다!"
    else
      redirect_to video_path(@video), alert: "이 영상은 자막을 지원하지 않거나 가져올 수 없습니다."
    end
  end
end
