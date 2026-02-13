class AddLastSyncedAtToChannels < ActiveRecord::Migration[8.1]
  def change
    add_column :channels, :last_synced_at, :datetime
  end
end
