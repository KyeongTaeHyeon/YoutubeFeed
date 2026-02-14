class AddMetricsToVideosAndChannels < ActiveRecord::Migration[8.1]
  def change
    add_column :videos, :view_count, :integer, default: 0
    add_column :channels, :subscriber_count, :integer, default: 0
  end
end
