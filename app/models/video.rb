class Video < ApplicationRecord
  belongs_to :channel

  def viral_score
    return 0.0 if channel.subscriber_count.to_i == 0
    (view_count.to_f / channel.subscriber_count.to_f).round(4)
  end

  def viral?
    viral_score >= 1.0 # 최소 조회수가 구독자 수와 같거나 많아야 함
  end
end
