# The size of a player's grid. The match page gets it from here too.
module Grid
  ROWS = ("A".."J").to_a.freeze
  COLUMNS = (1..10).to_a.freeze

  # Rows and columns count from 1.
  def self.include?(row, column)
    row.between?(1, ROWS.size) && column.between?(1, COLUMNS.size)
  end
end
