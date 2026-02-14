class PersonalizedRecommendationService
  def initialize(user)
    @user = user
  end

  def generate_daily_briefing
    interests = @user.topic_trackers.pluck(:keyword)
    return "관심 키워드를 먼저 등록해주세요!" if interests.empty?

    # 1. 최근 24시간 이내의 관련 콘텐츠 수집
    recent_articles = RssArticle.where("created_at > ?", 24.hours.ago)
                                .where(interests.map { |i| "title LIKE ?" }.join(" OR "), *interests.map { |i| "%#{i}%" })
                                .limit(10)
    
    recent_videos = Video.where("created_at > ?", 24.hours.ago)
                         .where(interests.map { |i| "title LIKE ?" }.join(" OR "), *interests.map { |i| "%#{i}%" })
                         .limit(5)

    return "최근 24시간 동안 새로운 소식이 없습니다." if recent_articles.empty? && recent_videos.empty?

    # 2. AI에게 전달할 텍스트 구성
    context = "사용자의 관심 키워드: #{interests.join(', ')}

"
    context += "최근 뉴스 기사:
"
    recent_articles.each { |a| context += "- #{a.title}
" }
    context += "
최근 유튜브 영상:
"
    recent_videos.each { |v| context += "- #{v.title}
" }

    # 3. Gemini를 통해 종합 브리핑 생성
    prompt = <<~PROMPT
      당신은 개인 뉴스 큐레이터입니다. 다음 제공된 뉴스 타이틀과 영상 목록을 바탕으로 사용자의 관심사에 맞춘 '오늘의 브리핑'을 작성해주세요.
      
      지침:
      1. 친절하고 전문적인 톤으로 작성하세요.
      2. 가장 중요한 소식 3가지를 선정하여 요약하고, 왜 이 소식이 사용자의 관심사와 관련 있는지 설명하세요.
      3. 마지막에는 '오늘의 인사이트' 한 문장을 덧붙여주세요.
      4. 한국어로 작성하세요.

      데이터:
      #{context}
    PROMPT

    summarize_with_gemini(prompt)
  end

  private

  def summarize_with_gemini(prompt)
    api_key = ENV['GEMINI_API_KEY']
    return "API Key가 설정되지 않았습니다." unless api_key

    headers = {
      'Content-Type' => 'application/json',
      'x-goog-api-key' => api_key
    }

    body = {
      contents: [{
        parts: [{ text: prompt }]
      }]
    }.to_json

    # AiSummaryService의 로직을 재사용하거나 직접 호출
    # 여기서는 단순화를 위해 직접 호출 로직을 포함합니다 (기존 서비스 모델 리스트 활용)
    models = [
      'gemini-2.0-flash',
      'gemini-2.0-flash-lite',
      'gemini-1.5-flash'
    ]

    models.each do |model|
      begin
        response = HTTParty.post(
          "https://generativelanguage.googleapis.com/v1beta/models/#{model}:generateContent",
          headers: headers,
          body: body
        )

        if response.success?
          result = JSON.parse(response.body)
          summary = result.dig('candidates', 0, 'content', 'parts', 0, 'text')
          return summary&.strip || "브리핑을 생성할 수 없습니다."
        end
      rescue => e
        next
      end
    end

    "죄송합니다. 현재 브리핑을 생성할 수 없습니다."
  end
end
