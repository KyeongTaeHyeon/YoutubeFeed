require 'net/http'
require 'json'
require 'uri'

class YoutubeService
  BASE_URL = 'https://www.googleapis.com/youtube/v3'

  def initialize(api_key: nil)
    @api_key = api_key || ENV['YOUTUBE_API_KEY'] || Rails.application.credentials.dig(:youtube, :api_key)
  end

  def fetch_channel_info(input)
    # Detect if input is ID, user URL, or handle
    channel_id = resolve_channel_id(input)
    return nil unless channel_id

    response = request("/channels", {
      part: 'snippet,contentDetails',
      id: channel_id
    })

    return nil unless response['items']&.any?

    item = response['items'].first
    snippet = item['snippet']
    
    {
      channel_id: item['id'],
      title: snippet['title'],
      description: snippet['description'],
      thumbnail_url: snippet['thumbnails']['high']['url'],
      custom_url: snippet['customUrl'],
      uploads_playlist_id: item['contentDetails']['relatedPlaylists']['uploads']
    }
  end

  def fetch_recent_videos(channel_id)
    # First get the uploads playlist ID if not known, but we can search or use playlistItems
    # Using 'search' costs 100 quota units, using 'playlistItems' costs 1 unit.
    # So getting uploads playlist ID then querying that is better.
    
    # Check if we already have uploads_playlist_id. If not, fetch channel info first?
    # For now, let's assume we search by channelId for 'date' order to resolve uploads.
    # Actually, the most efficient way is playlistItems on the uploads playlist.
    
    # But to keep it simple initially, let's just do a search (expensive quota) OR 
    # fetch channel to get uploads ID -> then playlistItems.
    
    # Let's try searching for video type directly first as it's easier to implement "fetch recent videos" 
    # without needing the uploads_ID stored yet (though we should store it).
    
    # Optimization: Use search for simplicity of implementation now, optimize to playlistItems later if needed.
    # Search cost: 100 units. PlaylistItems cost: 1 unit.
    # We should definitely use PlaylistItems.
    
    uploads_id = get_uploads_id(channel_id)
    return [] unless uploads_id

    response = request("/playlistItems", {
      part: 'snippet,contentDetails',
      playlistId: uploads_id,
      maxResults: 50
    })

    return [] unless response['items']

    response['items'].map do |item|
      snippet = item['snippet']
      {
        video_id: snippet['resourceId']['videoId'],
        title: snippet['title'],
        description: snippet['description'],
        thumbnail_url: snippet['thumbnails']['high']['url'],
        published_at: snippet['publishedAt']
      }
    end
  end

  private

  def request(path, params)
    params[:key] = @api_key
    uri = URI("#{BASE_URL}#{path}")
    uri.query = URI.encode_www_form(params)

    res = Net::HTTP.get_response(uri)
    if res.is_a?(Net::HTTPSuccess)
      JSON.parse(res.body)
    else
      parsed_error = JSON.parse(res.body) rescue { "error" => { "message" => res.body } }
      error_msg = parsed_error.dig("error", "message") || res.message
      Rails.logger.error("YouTube API Error [#{res.code}]: #{error_msg}")
      {}
    end
  end

  def resolve_channel_id(input)
    # If input looks like a channel ID (starts with UC and 24 chars)
    return input if input.match?(/^UC[\w-]{21,22}$/)

    # Handle full URLs
    if input.include?('youtube.com') || input.include?('youtu.be')
      # simple regex for handle or channel id in url
      if input =~ /\/channel\/(UC[\w-]{21,22})/
        return $1
      elsif input =~ /@([\w.-]+)/
        return fetch_id_by_handle($1)
      end
    end

    # Treat as handle if starts with @
    if input.start_with?('@')
      return fetch_id_by_handle(input[1..-1])
    end

    nil
  end

  def fetch_id_by_handle(handle)
    response = request("/channels", {
      part: 'id',
      forHandle: "@#{handle}"
    })
    
    response.dig('items', 0, 'id')
  end
  
  def get_uploads_id(channel_id)
    response = request("/channels", {
      part: 'contentDetails',
      id: channel_id
    })
    response.dig('items', 0, 'contentDetails', 'relatedPlaylists', 'uploads')
  end
end
