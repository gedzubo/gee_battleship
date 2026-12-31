class CreateShips < ActiveRecord::Migration[8.1]
  def change
    create_table :ships do |t|
      t.references :player, null: false, foreign_key: true, index: false
      t.string :type, null: false
      # The leftmost or topmost cell. Both count from 1, so B7 is row 2, column 7.
      t.integer :row, null: false
      t.integer :column, null: false
      t.string :direction, null: false

      t.timestamps
      t.index [ :player_id, :type ], unique: true
      t.check_constraint "type IN ('carrier', 'battleship', 'cruiser', 'submarine', 'destroyer')", name: "ships_type"
      t.check_constraint "direction IN ('horizontal', 'vertical')", name: "ships_direction"
      t.check_constraint "\"row\" BETWEEN 1 AND 10 AND \"column\" BETWEEN 1 AND 10", name: "ships_position"
    end

    # Empty until the player locks their fleet.
    add_column :players, :ready_at, :datetime
  end
end
