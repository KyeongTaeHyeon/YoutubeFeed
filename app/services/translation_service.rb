require 'net/http'
require 'uri'
require 'json'

class TranslationService
  def self.translate(text)
    return text if text.blank?

    if ENV['DEEPL_AUTH_KEY'].present?
      translate_with_deepl(text)
    elsif ENV['OD_PAPAGO_ID'].present? && ENV['OD_PAPAGO_SECRET'].present?
      translate_with_papago(text)
    else
      "[번역] #{text}" # Fallback for testing without keys
    end
  rescue StandardError => e
    Rails.logger.error "Translation failed: #{e.message}"
    "[오류] #{text}"
  end

  private

  def self.translate_with_deepl(text)
    uri = URI("https://api-free.deepl.com/v2/translate")
    req = Net::HTTP::Post.new(uri)
    req['Authorization'] = "DeepL-Auth-Key #{ENV['DEEPL_AUTH_KEY']}"
    req.set_form_data({
      'text' => text,
      'target_lang' => 'KO'
    })

    res = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true) do |http|
      http.request(req)
    end

    if res.is_a?(Net::HTTPSuccess)
      JSON.parse(res.body)['translations'][0]['text']
    else
      Rails.logger.error "DeepL API Error: #{res.body}"
      "[DeepL 오류] #{text}"
    end
  end

  def self.translate_with_papago(text)
    uri = URI("https://naveropenapi.apigw.ntruss.com/nmt/v1/translation")
    req = Net::HTTP::Post.new(uri)
    req['X-NCP-APIGW-API-KEY-ID'] = ENV['OD_PAPAGO_ID']
    req['X-NCP-APIGW-API-KEY'] = ENV['OD_PAPAGO_SECRET']
    req['Content-Type'] = 'application/json'
    
    req.body = {
      source: 'en', # Auto-detect is better but 'en'/'ja' is usually the source
      target: 'ko',
      text: text
    }.to_json

    # Note: Papago NMT requires source language. 
    # For a robust solution, we might need language detection first or set 'source' to 'auto' if supported (Papago usually needs specific source).
    # Since we are targeting Japanese/English, we might need a detector. 
    # For now, let's try 'ja' as source since the user mentioned Japanese news.
    # Actually, let's use 'ja' as default source for now based on user request "Japanese IT News".
    # User also mentioned "English" in the plan? The user request said "Japanese IT News -> Youtube".
    # Let's adjust Papago to assume Japanese for now or implement detection later.
    
    # Re-reading user request: "일본 IT 뉴스 -> 유튜브 영상화"
    # So 'ja' -> 'ko' is the primary goal.

    req.body = {
      source: 'ja',
      target: 'ko',
      text: text
    }.to_json

    res = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true) do |http|
      http.request(req)
    end

    if res.is_a?(Net::HTTPSuccess)
      JSON.parse(res.body)['message']['result']['translatedText']
    else
      Rails.logger.error "Papago API Error: #{res.body}"
      "[Papago 오류] #{text}"
    end
  end
end
