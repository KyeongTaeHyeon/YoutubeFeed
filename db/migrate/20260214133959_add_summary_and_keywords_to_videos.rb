class AddSummaryAndKeywordsToVideos < ActiveRecord::Migration[8.1]
  def change
    add_column :videos, :summary, :text
    add_column :videos, :keywords, :string
  end
end
