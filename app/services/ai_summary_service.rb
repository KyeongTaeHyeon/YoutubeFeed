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

  def self.summarize(text)
    return nil if text.blank?
    
    api_key = ENV['GEMINI_API_KEY']
    return "API Key가 설정되지 않았습니다." unless api_key

    headers = {
      'Content-Type' => 'application/json',
      'x-goog-api-key' => api_key
    }

    body = {
      contents: [{
        parts: [{ text: "다음 뉴스 기사를 한국어로 핵심만 3줄로 요약해줘:\n\n#{text}" }]
      }]
    }.to_json

    last_error = nil

    MODELS.each do |model|
      begin
        # Rails.logger.info "Attempting summary with model: #{model}"
        response = post("/models/#{model}:generateContent", headers: headers, body: body)

        if response.success?
          result = JSON.parse(response.body)
          summary = result.dig('candidates', 0, 'content', 'parts', 0, 'text')
          return summary&.strip || "요약된 내용이 없습니다."
        elsif response.code == 429 || response.code == 503
          # Quota exceeded or temporary server error - try next model
          Rails.logger.warn "Gemini Model #{model} failed with #{response.code}. Retrying next model..."
          last_error = "모든 모델의 사용 한도가 초과되었습니다. (429 Quota Exceeded)"
          next
        else
          # Fatal error (e.g. 400 Bad Request) - do not retry
          Rails.logger.error "Gemini API Error (#{model}): #{response.code} - #{response.body}"
          return "요약을 생성할 수 없습니다. (API 오류: #{response.code})"
        end
      rescue => e
        Rails.logger.error "Gemini API Exception (#{model}): #{e.message}"
        last_error = "요약 중 시스템 오류가 발생했습니다: #{e.message}"
        next
      end
    end

    # If loop completes without returning, all models failed
    return last_error || "요약 생성 실패 (모든 모델 응답 없음)"
  end
end
