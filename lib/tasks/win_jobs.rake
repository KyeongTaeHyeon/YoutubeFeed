namespace :win do
  desc "윈도우 환경에서 백그라운드 작업을 안전하게 실행합니다"
  task start: :environment do
    puts "[Windows Background Jobs] 시스템을 시작합니다..."
    
    # 윈도우 시그널 에러 방지
    def trap(sig, &block); end

    # 1. 즉시 실행 (에러 방지를 위해 Job 클래스를 직접 호출)
    puts "[Initial Run] 즉시 데이터 수집을 시작합니다..."
    begin
      RssFetchJob.new.perform
      VideoFetchJob.new.perform
      puts "[Initial Run] 첫 수집 완료."
    rescue => e
      puts "[Initial Run Error] #{e.message}"
    end

    # 2. 1시간 주기 스케줄러 실행 (별도 스레드)
    scheduler_thread = Thread.new do
      puts "[Scheduler] 스케줄러가 활성화되었습니다. (1시간마다 업데이트)"
      loop do
        sleep 3600 # 1시간 대기
        puts "[Scheduled Task] 주기적 업데이트 시작..."
        RssFetchJob.new.perform
        VideoFetchJob.new.perform
      rescue => e
        puts "[Scheduled Task Error] #{e.message}"
      end
    end

    # 3. 메인 스레드 유지
    puts "[System] 백그라운드 감시 중... (종료하려면 이 창을 닫으세요)"
    begin
      # 스케줄러 스레드가 죽지 않도록 대기
      scheduler_thread.join
    rescue Interrupt
      puts "\n[System] 종료 중..."
      scheduler_thread.kill
    end
  end
end
