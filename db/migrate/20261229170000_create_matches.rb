class CreateMatches < ActiveRecord::Migration[8.1]
  def change
    create_table :matches do |t|
      t.datetime :finished_at

      t.timestamps
    end

    create_table :players do |t|
      t.references :match, null: false, foreign_key: true, index: false
      t.references :user, null: false, foreign_key: true
      # Empty while the match is open.
      t.string :result

      t.timestamps
      t.index [ :match_id, :user_id ], unique: true
      t.index :user_id, unique: true, where: "result IS NULL", name: "index_players_on_one_open_match_per_user"
    end
  end
end
