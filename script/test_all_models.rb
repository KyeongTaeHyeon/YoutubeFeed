require 'httparty'
require 'json'
require 'dotenv'
Dotenv.load

api_key = ENV['GEMINI_API_KEY']
models = [
  'gemini-1.5-flash',
  'gemini-1.5-pro',
  'gemini-2.0-flash-exp',
  'gemini-2.0-flash-lite-preview-02-05',
  'gemini-2.0-flash'
]

puts "==== [AI 모델 전수 조사] ===="
working_model = nil

models.each do |model|
  print "모델 #{model} 테스트 중... "
  begin
    response = HTTParty.post(
      "https://generativelanguage.googleapis.com/v1beta/models/#{model}:generateContent?key=#{api_key}",
      headers: { 'Content-Type' => 'application/json' },
      body: { contents: [{ parts: [{ text: 'Please respond with only the word OK' }] }] }.to_json,
      timeout: 10
    )

    if response.success?
      puts "✅ 성공!"
      working_model = model unless working_model
    else
      error_msg = JSON.parse(response.body).dig('error', 'message') || "알 수 없는 에러"
      puts "❌ 실패 (#{response.code}): #{error_msg[0..60]}"
    end
  rescue => e
    puts "❌ 에러 발생: #{e.message}"
  end
end

if working_model
  puts "
[결론] 현재 사용 가능한 모델: #{working_model}"
else
  puts "
[결론] ‼️ 현재 모든 모델의 할당량이 소진되었거나 API 키에 문제가 있습니다."
end
