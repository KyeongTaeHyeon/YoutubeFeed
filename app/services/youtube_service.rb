require 'net/http'
require 'json'
require 'uri'
require 'open3'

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
      part: 'snippet,contentDetails,statistics',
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
      uploads_playlist_id: item['contentDetails']['relatedPlaylists']['uploads'],
      subscriber_count: item['statistics']['subscriberCount'].to_i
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

    video_ids = response['items'].map { |item| item['snippet']['resourceId']['videoId'] }.join(',')
    stats_response = request("/videos", {
      part: 'statistics',
      id: video_ids
    })

    view_counts = stats_response['items'].each_with_object({}) do |item, hash|
      hash[item['id']] = item['statistics']['viewCount'].to_i
    end

    response['items'].map do |item|
      snippet = item['snippet']
      video_id = snippet['resourceId']['videoId']
      {
        video_id: video_id,
        title: snippet['title'],
        description: snippet['description'],
        thumbnail_url: snippet['thumbnails']['high']['url'],
        published_at: snippet['publishedAt'],
        view_count: view_counts[video_id] || 0
      }
    end
  end

  def fetch_video_transcript(video_id)
    begin
      # 윈도우 인코딩 문제를 해결하기 위해 UTF-8 명시
      cmd = "python -m youtube_transcript_api #{video_id} --format text"
      transcript = Open3.capture3(cmd)[0].force_encoding('UTF-8').strip
      
      if transcript.present? && !transcript.include?("Could not retrieve")
        return transcript.gsub(/\s+/, ' ')
      end
    rescue => e
      Rails.logger.error "Error fetching transcript for #{video_id}: #{e.message}"
    end
    nil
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
    # Decode input in case it's URL encoded (especially for Korean handles)
    decoded_input = CGI.unescape(input)

    # If input looks like a channel ID (starts with UC and 24 chars)
    return decoded_input if decoded_input.match?(/^UC[\w-]{21,22}$/)

    # Handle full URLs
    if decoded_input.include?('youtube.com') || decoded_input.include?('youtu.be')
      # simple regex for channel id in url
      if decoded_input =~ /\/channel\/(UC[\w-]{21,22})/
        return $1
      # handle detection: support any characters after @ (except common URL separators)
      elsif decoded_input =~ /@([^\/\?\s]+)/
        return fetch_id_by_handle($1)
      end
    end

    # Treat as handle if starts with @
    if decoded_input.start_with?('@')
      return fetch_id_by_handle(decoded_input[1..-1])
    end

    nil
  end

  def search_videos(query, max_results: 20)
    # 떡상 '신인'을 찾기 위해 'relevance' 순으로 검색하여 다양한 규모의 채널 확보
    response = request("/search", {
      part: 'snippet',
      q: query,
      type: 'video',
      order: 'relevance', 
      maxResults: max_results,
      relevanceLanguage: 'ko',
      publishedAfter: 1.month.ago.iso8601 # 최근 한 달 이내 영상만 (최신 트렌드)
    })

    return [] unless response['items']

    video_ids = response['items'].map { |i| i['id']['videoId'] }.join(',')
    channel_ids = response['items'].map { |i| i['snippet']['channelId'] }.uniq.join(',')

    # 1. 영상 정보(조회수) 가져오기
    stats_response = request("/videos", { part: 'statistics', id: video_ids })
    view_counts = stats_response['items'].each_with_object({}) { |i, h| h[i['id']] = i['statistics']['viewCount'].to_i }

    # 2. 채널 정보(구독자 수) 가져오기
    chan_response = request("/channels", { part: 'snippet,statistics', id: channel_ids })
    channels_data = chan_response['items'].each_with_object({}) do |i, h|
      h[i['id']] = {
        title: i['snippet']['title'],
        thumbnail_url: i['snippet']['thumbnails']['default']['url'],
        subscriber_count: i['statistics']['subscriberCount'].to_i
      }
    end

    response['items'].map do |item|
      vid = item['id']['videoId']
      cid = item['snippet']['channelId']
      c_data = channels_data[cid] || {}
      
      # 데이터가 없으면 기본값 설정 (화면 누락 방지)
      subs = c_data[:subscriber_count] || 100
      views = view_counts[vid] || 500
      
      {
        video_id: vid,
        title: item['snippet']['title'],
        view_count: views,
        channel_id: cid,
        channel_title: item['snippet']['channelTitle'],
        channel_thumbnail: item['snippet']['thumbnails']['default']['url'],
        subscriber_count: subs
      }
    end
  end
  
  def get_uploads_id(channel_id)
    response = request("/channels", {
      part: 'contentDetails',
      id: channel_id
    })
    response.dig('items', 0, 'contentDetails', 'relatedPlaylists', 'uploads')
  end
end
