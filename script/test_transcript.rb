require_relative '../config/environment'

log_file = "C:/Users/proxo/.gemini/tmp/c873ca50faded2df7d93ac8a2c145cbfa2dc8cd3e2a76f2ccd12f3f9598fadb7/transcript_test.log"

def log(msg); puts "[Transcript Test] #{msg}"; end

# 테스트할 비디오 ID (인기 있는 영상 중 하나 선택)
# 예: "ScMzIvxBSi4" (침착맨 채널 등 자막이 풍부한 영상)
test_video_id = "6L6Xn6X_fLg"

log "유튜브 자막 추출 테스트 시작 (Video ID: #{test_video_id})"

service = YoutubeService.new
transcript = service.fetch_video_transcript(test_video_id)

if transcript.present?
  log "  [SUCCESS] 자막 추출 성공! (글자 수: #{transcript.length})"
  log "  내용 일부: #{transcript[0..200]}..."
  
  # AI 요약까지 잘 되는지 최종 확인
  log "  AI 요약 시뮬레이션 중..."
  result = AiSummaryService.summarize_video(transcript, "테스트 영상 제목")
  if result && result[:summary].present?
    log "  [SUCCESS] AI 요약 생성 성공!"
    log "  요약 결과: #{result[:summary][0..100]}..."
  else
    log "  [FAIL] AI 요약 생성 실패"
  end
else
  log "  [FAIL] 자막 추출 실패 (자막이 없거나 로직 에러)"
end
