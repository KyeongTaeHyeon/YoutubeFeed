require 'httparty'
require 'json'

class AiSummaryService
  include HTTParty
  base_uri 'https://generativelanguage.googleapis.com/v1beta'

  MODELS = [
    'gemini-2.5-flash',
    'gemini-2.5-pro',
    'gemini-2.0-flash',
    'gemini-2.0-flash-lite',
    'gemini-2.0-flash-001',
    'gemini-2.0-flash-lite-001'
  ]

  def self.summarize_video(transcript, title)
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

    MODELS.each do |model|
      begin
        response = post("/models/#{model}:generateContent", headers: headers, body: body)
        if response.success?
          result = JSON.parse(response.body)
          raw_text = result.dig('candidates', 0, 'content', 'parts', 0, 'text')
          # JSON 추출 로직 보강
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
        end
      rescue => e
        Rails.logger.error "Gemini API Error (#{model}): #{e.message}"
        next
      end
    end
    { summary: "AI 서비스 응답 지연 또는 오류", keywords: "" }
  end
end
