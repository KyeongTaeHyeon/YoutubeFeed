class AddInterestKeywordsToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :interest_keywords, :text
  end
end
