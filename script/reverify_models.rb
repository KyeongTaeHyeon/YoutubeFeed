require 'httparty'
require 'json'
require 'dotenv'
Dotenv.load

api_key = ENV['GEMINI_API_KEY']
# 정확한 모델 식별자 테스트
models = [
  'gemini-1.5-flash-8b',
  'gemini-1.5-flash',
  'gemini-1.5-pro'
]

puts "==== [AI 모델 정확도 재검증] ===="
working_model = nil

models.each do |model|
  print "모델 #{model} 테스트 중... "
  response = HTTParty.post(
    "https://generativelanguage.googleapis.com/v1beta/models/#{model}:generateContent?key=#{api_key}",
    headers: { 'Content-Type' => 'application/json' },
    body: { contents: [{ parts: [{ text: 'hi' }] }] }.to_json
  )

  if response.success?
    puts "✅ 성공!"
    working_model = model
    break # 하나라도 성공하면 중단
  else
    puts "❌ 실패 (#{response.code})"
  end
end

puts "
최종 선택된 모델: #{working_model || '없음'}"
