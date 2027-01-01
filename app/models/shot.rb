# One player's shot at a cell on the opponent's grid. It is never changed. Whether it hit follows
# from the opponent's ships, so that isn't saved.
class Shot < ApplicationRecord
  belongs_to :match
  belongs_to :player

  def cell = [ row, column ]

  def on_grid?
    row && column && Grid.include?(row, column)
  end
end
