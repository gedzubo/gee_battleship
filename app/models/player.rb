# A user taking part in a match.
class Player < ApplicationRecord
  belongs_to :match
  belongs_to :user
  has_many :ships, -> { order(:id) }, dependent: :destroy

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
      else
        errors.add(:base, "Those positions aren't allowed. Move your ships and try again.")
      end
    end
    return false if errors.any?

    InertiaRails.broadcast(match, :placement)
    true
  end

  def resign
    # The lock makes sure that only one of two simultaneous resignations counts.
    match.with_lock do
      next if match.finished_at?

      match.players.each { |player| player.update!(result: player == self ? :lost : :won) }
      match.update!(finished_at: Time.current)
    end
    InertiaRails.broadcast(match, :result)
  end
end
