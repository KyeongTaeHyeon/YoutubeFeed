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
    return nil if transcript.blank?
    
    prompt = <<~PROMPT
      다음은 유튜브 영상의 자막 전체 내용입니다. 영상의 제목은 "#{title}" 입니다.
      이 내용을 바탕으로 다음 형식에 맞춰 한국어로 요약해주세요:

      1. **전체 핵심 요약 (3줄)**: 영상이 궁극적으로 전달하려는 메시지를 요약하세요.
      2. **주요 포인트**: 영상에서 언급된 핵심 내용 3~5가지를 불렛포인트로 정리하세요.
      3. **결론 및 인사이트**: 이 영상을 통해 얻을 수 있는 유익한 정보나 시사점을 작성하세요.

      자막 내용:
      #{transcript[0..15000]}
    PROMPT

    generate_summary(prompt)
  end

  def self.summarize(text)
    return nil if text.blank?
    prompt = "다음 뉴스 기사를 한국어로 핵심만 3줄로 요약해줘:\n\n#{text}"
    generate_summary(prompt)
  end

  private

  def self.generate_summary(prompt)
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

    last_error = nil

    MODELS.each do |model|
      begin
        response = post("/models/#{model}:generateContent", headers: headers, body: body)

        if response.success?
          result = JSON.parse(response.body)
          summary = result.dig('candidates', 0, 'content', 'parts', 0, 'text')
          return summary&.strip || "요약된 내용이 없습니다."
        elsif response.code == 429 || response.code == 503
          next
        end
      rescue => e
        next
      end
    end

    "요약 생성 실패"
  end
end
