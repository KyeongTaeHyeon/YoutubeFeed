namespace :win do
  desc "윈도우 전용: 라이브러리 충돌 없이 백그라운드 작업을 실행합니다"
  task start: :environment do
    puts "[System] 윈도우 전용 무중단 엔진 가동..."
    
    # 윈도우 시그널 에러 방지
    def trap(sig, &block); end

    # 작업을 수행하는 핵심 로직
    def run_all_tasks
      puts "\n[#{Time.current.strftime('%H:%M:%S')}] 수집 및 요약 작업 시작..."
      
      # 1. RSS 수집
      begin
        RssFetchJob.new.perform
        puts "  - RSS 수집 완료"
      rescue => e
        puts "  - RSS 수집 중 에러: #{e.message}"
      end

      # 2. 유튜브 수집
      begin
        VideoFetchJob.new.perform
        puts "  - 유튜브 수집 완료"
      rescue => e
        puts "  - 유튜브 수집 중 에러: #{e.message}"
      end

      # 3. AI 요약 처리 (최근 20개씩)
      puts "  - AI 요약 및 키워드 추출 진행 중..."
      [RssArticle, Video].each do |model|
        model.where(summary: [nil, ""]).order(created_at: :desc).limit(20).each do |record|
          begin
            # perform_later 대신 직접 perform 호출 (큐 에러 방지)
            AiSummaryJob.new.perform(model.name, record.id)
            print "." # 진행 표시
          rescue => e
            puts "\n  - [#{model.name}] 요약 에러: #{e.message}"
          end
        end
      end
      puts "\n[#{Time.current.strftime('%H:%M:%S')}] 모든 작업 완료."
    end

    # 1. 즉시 첫 실행
    run_all_tasks

    # 2. 1시간마다 반복 실행
    puts "\n[System] 엔진이 활성화되었습니다. 1시간마다 자동으로 실행됩니다."
    puts "[System] 종료하려면 이 창을 닫으세요."
    
    begin
      loop do
        sleep 3600
        run_all_tasks
      end
    rescue Interrupt
      puts "\n[System] 종료되었습니다."
    end
  end
end
