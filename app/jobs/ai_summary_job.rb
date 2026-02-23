class AiSummaryJob < ApplicationJob
  queue_as :default

  def perform(record_type, record_id)
    # 윈도우 무중단 엔진 환경에서 클래스 로드 보장
    require_dependency Rails.root.join('app/services/personalized_recommendation_service.rb').to_s rescue nil
    
    record = record_type.constantize.find_by(id: record_id)
    return unless record && record.summary.blank?

    if record.is_a?(RssArticle)
      text = record.content.presence || record.description.presence
      return unless text
      result = AiSummaryService.summarize_article(text)
    elsif record.is_a?(Video)
      # 1. 자막 가져오기 시도
      transcript = YoutubeService.new.fetch_video_transcript(record.video_id)
      
      if transcript.present?
        # 자막이 있으면 자막 기반 요약 (제목과 함께 전달)
        result = AiSummaryService.summarize_video(transcript, record.title)
      elsif record.description.present?
        # 자막이 없으면 기존 설명 기반 요약
        result = AiSummaryService.summarize_article(record.description)
      end
    end

    if result && result[:summary].present?
      # 결과에 '오류'나 '실패'라는 단어가 없을 때만 저장
      unless result[:summary].include?("오류") || result[:summary].include?("실패")
        record.update(summary: result[:summary], keywords: result[:keywords])
        
        # 사용자 관심사 매칭 (단일 사용자로 가정하거나, 모든 사용자 루프 가능)
        # 우선은 첫 번째 사용자의 관심사에 매칭되는지 확인
        user = User.first
        if user && PersonalizedRecommendationService.respond_to?(:match_user_interests)
          if PersonalizedRecommendationService.match_user_interests(user, record)
            record.update(is_recommended: true)
          end
        end
      end

      # 실시간 브로드캐스트 (RSS 기사의 경우)
      if record.is_a?(RssArticle) && record.summary.present?
        Turbo::StreamsChannel.broadcast_replace_to(
          "rss_articles",
          target: "summary_#{record.id}",
          partial: "rss_articles/summary",
          locals: { article: record }
        )
      end
    end
  end
end
