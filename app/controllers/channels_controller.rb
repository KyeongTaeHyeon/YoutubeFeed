class ChannelsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_channel, only: [:edit, :update, :destroy]

  def index
    @channels = current_user.channels
  end

  def new
    @channel = current_user.channels.new
  end

  def create
    # 추천 페이지에서 직접 channel_id를 넘긴 경우와 폼에서 url을 넘긴 경우 모두 처리
    identifier = params[:channel_id].presence || (params[:channel].present? ? channel_params[:url] : nil)

    if identifier.blank?
      flash.now[:alert] = "Channel ID or URL is required"
      @channel = current_user.channels.new
      render :new, status: :unprocessable_entity and return
    end

    service = YoutubeService.new
    info = service.fetch_channel_info(identifier)

    if info
      # 현재 사용자의 구독 목록에서 해당 채널을 찾거나 새로 생성합니다.
      @channel = current_user.channels.find_or_initialize_by(channel_id: info[:channel_id])
      @channel.assign_attributes(info.slice(:title, :description, :thumbnail_url, :custom_url, :subscriber_count))
      @channel.url = "https://www.youtube.com/channel/#{info[:channel_id]}" if @channel.url.blank?
      
      # 카테고리 설정
      if params[:channel].present?
        if channel_params[:new_category_name].present?
          category = Category.find_or_create_by(name: channel_params[:new_category_name])
          @channel.category = category
        elsif channel_params[:category_id].present?
          @channel.category_id = channel_params[:category_id]
        end
      end

      if @channel.save
        # 구독 정보가 바뀌었으므로 추천 캐시 초기화
        Rails.cache.delete("viral_videos_discovery_#{current_user.id}")
        Rails.cache.delete("viral_channels_discovery_#{current_user.id}")

        # 최근 영상 즉시 가져오기
        videos = service.fetch_recent_videos(@channel.channel_id)
        if videos.any?
          videos.each do |v_data|
            video = @channel.videos.find_or_initialize_by(video_id: v_data[:video_id])
            video.update(v_data)
          end
        end

        redirect_to root_path, notice: "Channel subscribed: #{@channel.title}"
      else
        flash.now[:alert] = "Could not save channel: #{@channel.errors.full_messages.join(', ')}"
        render :new, status: :unprocessable_entity
      end
    elsif YoutubeService.quota_exceeded?
      flash.now[:alert] = "유튜브 API 할당량이 초과되었습니다. 잠시 후(또는 내일) 다시 시도해주세요."
      @channel = current_user.channels.new
      render :new, status: :unprocessable_entity
    else
      flash.now[:alert] = "Channel not found or invalid identifier"
      @channel = current_user.channels.new
      render :new, status: :unprocessable_entity
    end
  rescue StandardError => e
    Rails.logger.error "Channel subscription error: #{e.message}"
    flash.now[:alert] = "An error occurred: #{e.message}"
    @channel = current_user.channels.new
    render :new, status: :unprocessable_entity
  end

  def edit
  end

  def update
    if @channel.update(channel_params)
      if channel_params[:new_category_name].present?
        category = Category.find_or_create_by(name: channel_params[:new_category_name])
        @channel.update(category: category)
      end
      redirect_to root_path, notice: "Channel updated successfully"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @channel.destroy
    # 구독 취소 시에도 캐시 초기화 (목록 갱신)
    Rails.cache.delete("viral_videos_discovery_#{current_user.id}")
    Rails.cache.delete("viral_channels_discovery_#{current_user.id}")
    redirect_to root_path, notice: "Unsubscribed from channel"
  end

  private

  def set_channel
    @channel = current_user.channels.find(params[:id])
  end

  def channel_params
    params.fetch(:channel, {}).permit(:url, :category_id, :new_category_name)
  end
end
