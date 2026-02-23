require 'httparty'
require 'json'

class AiSummaryService
  include HTTParty
  base_uri 'https://generativelanguage.googleapis.com/v1beta'

  # API listModels를 통해 확인된 실제 작동 모델명들
  MODELS = [
    'models/gemini-2.0-flash',
    'models/gemini-2.0-flash-001',
    'models/gemini-2.0-flash-lite',
    'models/gemini-1.5-flash',
    'models/gemini-1.5-flash-8b',
    'models/gemini-1.5-pro',
    'models/gemini-flash-latest',
    'models/gemini-pro-latest'
  ]

  # AI 할당량 초과 여부 확인
  def self.quota_exceeded?
    Rails.cache.read('gemini_api_quota_exceeded').present?
  end

  def self.summarize_video(transcript, title)
    return nil if quota_exceeded?
    prompt = <<~PROMPT
      유튜브 영상 내용을 요약해주세요.
      제목: "#{title}"
      #{transcript.present? ? "자막 내용:\n#{transcript[0..15000]}" : "상세 설명 기반으로 실제 내용을 추론하여 요약해주세요."}
      
      반드시 아래 JSON 형식을 지켜주세요:
      {
        "summary": "1. 핵심 요약\\n2. 주요 포인트\\n3. 결론",
        "keywords": "키워드1, 키워드2..."
      }
    PROMPT
    generate_json_summary(prompt)
  end

  def self.summarize_article(text)
    return nil if quota_exceeded?
    return nil if text.blank?
    prompt = <<~PROMPT
      다음 뉴스 기사를 한국어로 요약하고 키워드를 뽑아주세요.
      반드시 아래 JSON 형식을 지켜주세요:
      {
        "summary": "핵심 내용 3줄 요약",
        "keywords": "키워드1, 키워드2, 키워드3"
      }

      기사 내용:
      #{text}
    PROMPT
    generate_json_summary(prompt)
  end

  private

  def self.generate_json_summary(prompt)
    api_key = ENV['GEMINI_API_KEY']
    return { summary: "API Key 설정 오류", keywords: "" } unless api_key

    headers = { 'Content-Type' => 'application/json', 'x-goog-api-key' => api_key }
    body = { contents: [{ parts: [{ text: prompt }] }] }.to_json

    MODELS.each do |model_name|
      begin
        response = post("/#{model_name}:generateContent", headers: headers, body: body)
        
        if response.success?
          result = JSON.parse(response.body)
          raw_text = result.dig('candidates', 0, 'content', 'parts', 0, 'text')
          
          json_match = raw_text.match(/\{[\s\S]*\}/m)
          if json_match
            begin
              parsed = JSON.parse(json_match[0])
              return { 
                summary: parsed['summary'] || "요약 내용 없음", 
                keywords: parsed['keywords'] || "" 
              }
            rescue JSON::ParserError
              return { summary: raw_text[0..500], keywords: "" }
            end
          end
        elsif response.code == 429
          # 할당량 초과 시 기록
          Rails.cache.write('gemini_api_quota_exceeded', true, expires_in: 30.minutes)
          next
        end
      rescue => e
        next
      end
    end
    nil
  end
end
