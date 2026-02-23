require 'net/http'
require 'json'
require 'uri'
require 'open3'

class YoutubeService
  BASE_URL = 'https://www.googleapis.com/youtube/v3'

  def initialize(api_key: nil)
    @api_key = api_key || ENV['YOUTUBE_API_KEY'] || Rails.application.credentials.dig(:youtube, :api_key)
  end

  # 할당량 초과 여부 확인
  def self.quota_exceeded?
    Rails.cache.read('youtube_api_quota_exceeded').present?
  end

  def fetch_channel_info(input)
    return nil if self.class.quota_exceeded?
    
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
    return [] if self.class.quota_exceeded?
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

  def search_videos(query, max_results: 20)
    return [] if self.class.quota_exceeded?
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

  def fetch_trending_keywords
    return [] if self.class.quota_exceeded?
    response = request("/videos", {
      part: 'snippet',
      chart: 'mostPopular',
      regionCode: 'KR',
      maxResults: 10
    })

    return [] unless response['items']

    keywords = response['items'].map do |item|
      title = item.dig('snippet', 'title')
      title.scan(/\[([^\]]+)\]|([가-힣\w]{2,10})/).flatten.compact
    end.flatten.uniq.first(15)

    excluded = ["영상", "조회수", "유튜브", "최근", "오늘", "무엇", "공개", "전격", "진실"]
    keywords.reject { |k| excluded.include?(k) || k.length < 2 }.first(8)
  end

  private

  def request(path, params)
    params[:key] = @api_key
    uri = URI("#{BASE_URL}#{path}")
    uri.query = URI.encode_www_form(params)

    res = Net::HTTP.get_response(uri)
    if res.is_a?(Net::HTTPSuccess)
      JSON.parse(res.body)
    elsif res.code == '403' && res.body.include?('quota')
      # 할당량 초과 시 1시간 동안 기록 (페이지 로딩 속도 저하 방지)
      Rails.cache.write('youtube_api_quota_exceeded', true, expires_in: 1.hour)
      Rails.logger.error("YouTube API Quota Exceeded. Skipping calls for 1 hour.")
      {}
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

  def get_uploads_id(channel_id)
    response = request("/channels", {
      part: 'contentDetails',
      id: channel_id
    })
    response.dig('items', 0, 'contentDetails', 'relatedPlaylists', 'uploads')
  end
end
