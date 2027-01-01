class CreateShots < ActiveRecord::Migration[8.1]
  def change
    create_table :shots do |t|
      t.references :match, null: false, foreign_key: true, index: false
      # The player who shot. The cell is on their opponent's grid.
      t.references :player, null: false, foreign_key: true, index: false
      # Counts from 1 through the whole match, across both players.
      t.integer :number, null: false
      t.integer :row, null: false
      t.integer :column, null: false

      t.timestamps
      t.index [ :match_id, :number ], unique: true
      t.index [ :player_id, :row, :column ], unique: true
      t.check_constraint "\"row\" BETWEEN 1 AND 10 AND \"column\" BETWEEN 1 AND 10", name: "shots_position"
    end

    add_column :players, :shoots_first, :boolean, null: false, default: false
    add_index :players, :match_id, unique: true, where: "shoots_first", name: "index_players_on_one_first_shooter_per_match"

    # Matches whose fleets were both locked before shooting existed.
    up_only do
      execute <<~SQL
        UPDATE players SET shoots_first = TRUE WHERE id IN (
          SELECT MIN(id) FROM players GROUP BY match_id HAVING COUNT(ready_at) = 2
        )
      SQL
    end
  end
end
