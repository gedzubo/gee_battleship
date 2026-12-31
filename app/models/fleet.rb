# The ships that each player places. The match page gets them from here too.
module Fleet
  SIZES = { carrier: 5, battleship: 4, cruiser: 3, submarine: 3, destroyer: 2 }.freeze

  def self.ships
    SIZES.map { |type, size| { type:, name: type.to_s.capitalize, size: } }
  end
end
