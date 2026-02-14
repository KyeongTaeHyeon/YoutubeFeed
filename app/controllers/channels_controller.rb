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
    url = channel_params[:url]

    if url.blank?
      flash.now[:alert] = "URL is required"
      @channel = current_user.channels.new
      render :new, status: :unprocessable_entity and return
    end

    service = YoutubeService.new
    info = service.fetch_channel_info(url)

    if info
      # 현재 사용자의 구독 목록에서 해당 채널을 찾거나 새로 생성합니다.
      @channel = current_user.channels.find_or_initialize_by(channel_id: info[:channel_id])
      @channel.assign_attributes(info.slice(:title, :description, :thumbnail_url, :custom_url))
      @channel.url = url
      
      # 카테고리 설정
      if channel_params[:new_category_name].present?
        category = Category.find_or_create_by(name: channel_params[:new_category_name])
        @channel.category = category
      elsif channel_params[:category_id].present?
        @channel.category_id = channel_params[:category_id]
      end

      if @channel.save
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
    else
      flash.now[:alert] = "Channel not found or invalid URL"
      @channel = current_user.channels.new(channel_params)
      render :new, status: :unprocessable_entity
    end
  rescue StandardError => e
    Rails.logger.error "Channel subscription error: #{e.message}"
    flash.now[:alert] = "An error occurred: #{e.message}"
    @channel = current_user.channels.new(channel_params)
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
    redirect_to root_path, notice: "Unsubscribed from channel"
  end

  private

  def set_channel
    @channel = current_user.channels.find(params[:id])
  end

  def channel_params
    params.require(:channel).permit(:url, :category_id, :new_category_name)
  end
end
