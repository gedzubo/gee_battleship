# A user taking part in a match.
class Player < ApplicationRecord
  belongs_to :match
  belongs_to :user
  has_many :ships, -> { order(:id) }, dependent: :destroy
  has_many :shots, -> { order(:number) }, dependent: :destroy

  enum :result, { won: "won", lost: "lost" }

  scope :open, -> { where(result: nil) }
  scope :finished, -> { where.not(result: nil) }

  def opponent
    match.players.find { |player| player != self }
  end

  def ready?
    ready_at?
  end

  # Locks the fleet for good. Returns false, with an error, if it breaks the rules. If the match
  # is over or this player is already ready, nothing changes, and the match page shows why.
  def get_ready(positions)
    # The lock keeps out a second attempt, or a resignation, at the same moment.
    match.with_lock do
      reload
      next if match.finished_at? || ready?

      fleet = positions.map { |position| Ship.new(position) }
      if Fleet.new(fleet).valid?
        update!(ships: fleet, ready_at: Time.current)
        [ self, opponent ].sample.update!(shoots_first: true) if opponent.ready?
      else
        errors.add(:base, "Those positions aren't allowed. Move your ships and try again.")
      end
    end
    return false if errors.any?

    InertiaRails.broadcast(match, :placement)
    true
  end

  # Returns false, with an error, if the shot isn't allowed. If the match is over, nothing changes,
  # and the match page shows why.
  def shoot(row:, column:)
    # The lock keeps out a second shot, or a resignation, at the same moment.
    match.with_lock do
      reload
      next if match.finished_at?

      if match.next_shooter == self
        save_shot(row, column)
      else
        errors.add(:base, "That shot didn't count, because it wasn't your turn.")
      end
    end
    return false if errors.any?

    InertiaRails.broadcast(match, match.finished_at? ? :result : :shots)
    true
  end

  def resign
    # The lock makes sure that only one of two simultaneous resignations counts.
    match.with_lock do
      next if match.finished_at?

      match.finish(winner: opponent, ended_by: :resignation)
    end
    InertiaRails.broadcast(match, :result)
  end

  private
    def save_shot(row, column)
      shot = Shot.new(match:, player: self, number: match.shots.count + 1, row:, column:)
      if !shot.on_grid?
        errors.add(:base, "That cell isn't on the grid.")
      elsif shots.exists?(row: shot.row, column: shot.column)
        errors.add(:base, "You had already shot at that cell. Choose another one.")
      else
        shot.save!
        match.finish(winner: self, ended_by: :sunk_fleet) if Fleet.new(opponent.ships).sunk?(shots.reload)
      end
    end
end
