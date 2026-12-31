# A ship in a player's locked fleet. It is never changed, so that finished matches can be replayed.
class Ship < ApplicationRecord
  DIRECTIONS = %w[ horizontal vertical ].freeze

  # Here, `type` is the kind of ship. Rails would otherwise read it as the name of a subclass.
  self.inheritance_column = nil

  belongs_to :player

  # Every cell the ship covers, as rows and columns, including any that are off the grid.
  def cells
    Array.new(size) { |index| direction == "horizontal" ? [ row, column + index ] : [ row + index, column ] }
  end

  def on_grid?
    size && row && column && DIRECTIONS.include?(direction) && cells.all? { |cell| Grid.include?(*cell) }
  end

  private
    def size = Fleet::SIZES[type&.to_sym]
end
