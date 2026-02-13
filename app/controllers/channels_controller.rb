class ChannelsController < ApplicationController
  def index
    if current_user
      @channels = current_user.channels
    else
      @channels = Channel.none
      redirect_to new_user_session_path, alert: "Please log in to see your channels."
    end
  end

  def new
    @channel = Channel.new
  end

  def create
    @channel = Channel.new(channel_params)
    @channel.user = current_user # 소유자 할당
    url = @channel.url

    if url.blank?
      flash.now[:alert] = "URL is required"
      render :new, status: :unprocessable_entity and return
    end

    service = YoutubeService.new
    info = service.fetch_channel_info(url)

    if info
      @channel = Channel.find_or_initialize_by(channel_id: info[:channel_id])
      # Exclude fields not in model if any
      @channel.assign_attributes(info.slice(:title, :description, :thumbnail_url, :custom_url))
      @channel.url = url # Preserve user input/URL for the view
      
      # Handle Category Assignment
      if channel_params[:new_category_name].present?
        category = Category.find_or_create_by(name: channel_params[:new_category_name])
        @channel.category = category
      elsif channel_params[:category_id].present?
        @channel.category_id = channel_params[:category_id]
      end

      if @channel.save
        # Fetch recent videos immediately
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
        Rails.logger.error "Channel save failed: #{@channel.errors.full_messages}"
        render :new, status: :unprocessable_entity
      end
    else
      flash.now[:alert] = "Channel not found or invalid URL"
      render :new, status: :unprocessable_entity
    end
  rescue StandardError => e
    Rails.logger.error "Channel subscription error: #{e.message}"
    flash.now[:alert] = "An error occurred: #{e.message}"
    render :new, status: :unprocessable_entity
  end

  def edit
    @channel = Channel.find(params[:id])
  end

  def update
    @channel = Channel.find(params[:id])
    if @channel.update(channel_params)
      # Handle Category Creation if needed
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
    @channel = Channel.find(params[:id])
    @channel.destroy
    redirect_to root_path, notice: "Unsubscribed from channel"
  end

  private

  def channel_params
    params.require(:channel).permit(:url, :category_id, :new_category_name)
  end
end
