# The rules for a player's ships. The match page checks the same rules in app/frontend/lib/fleet.ts,
# and test/fixtures/files/fleets.json keeps the two in agreement.
class Fleet
  SIZES = { carrier: 5, battleship: 4, cruiser: 3, submarine: 3, destroyer: 2 }.freeze

  # The ships each player has to place, for the match page.
  def self.ship_types
    SIZES.map { |type, size| { type:, name: type.to_s.capitalize, size: } }
  end

  def initialize(ships)
    @ships = ships
  end

  def valid?
    complete? && @ships.all?(&:on_grid?) && !overlapping?
  end

  def hit_by?(shot)
    @ships.any? { |ship| ship.cells.include?(shot.cell) }
  end

  # The ships whose every cell was hit.
  def sunk_by(shots)
    cells = shots.map(&:cell)
    @ships.select { |ship| (ship.cells - cells).empty? }
  end

  def sunk?(shots)
    sunk_by(shots).size == @ships.size
  end

  private
    def complete?
      @ships.map { |ship| ship.type.to_s }.sort == SIZES.keys.map(&:to_s).sort
    end

    # Ships may touch, but not overlap.
    def overlapping?
      @ships.flat_map(&:cells).tally.any? { |_, count| count > 1 }
    end
end
