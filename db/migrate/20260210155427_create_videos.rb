class CreateVideos < ActiveRecord::Migration[8.1]
  def change
    create_table :videos do |t|
      t.string :title
      t.string :video_id
      t.datetime :published_at
      t.text :description
      t.string :thumbnail_url
      t.references :channel, null: false, foreign_key: true

      t.timestamps
    end
    add_index :videos, :video_id
  end
end
