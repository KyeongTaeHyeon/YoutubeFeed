require_relative '../config/environment'

puts "==== [AI Summary Debugging] ===="

api_key = ENV['GEMINI_API_KEY']
if api_key.blank?
  puts "[CRITICAL] GEMINI_API_KEY가 설정되지 않았습니다! .env 파일을 확인하세요."
  exit 1
else
  puts "API Key found: #{api_key[0..5]}***"
end

# 테스트용 호출
puts "AI 서비스 호출 테스트 중..."
result = AiSummaryService.summarize_article("테스트용 뉴스 기사 내용입니다. 요약이 정상적으로 되는지 확인합니다.")

puts "
[결과 리포트]"
puts "Summary: #{result[:summary]}"
puts "Keywords: #{result[:keywords]}"

if result[:summary].include?("오류") || result[:summary].include?("지연")
  puts "
[실패 분석] AI 서비스가 정상적인 응답을 주지 않고 있습니다."
  # 더 자세한 에러를 보기 위해 직접 HTTP 호출 시뮬레이션
  response = HTTParty.post(
    "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=#{api_key}",
    headers: { 'Content-Type' => 'application/json' },
    body: { contents: [{ parts: [{ text: "안녕?" }] }] }.to_json
  )
  puts "HTTP Status: #{response.code}"
  puts "Full Response Body: #{response.body}"
else
  puts "
[성공] 서비스 로직은 정상입니다. 데이터 양이나 형식 문제일 수 있습니다."
end
