class CreateChannels < ActiveRecord::Migration[8.1]
  def change
    create_table :channels do |t|
      t.string :title
      t.string :channel_id
      t.string :thumbnail_url
      t.text :description
      t.string :custom_url

      t.timestamps
    end
    add_index :channels, :channel_id
  end
end
