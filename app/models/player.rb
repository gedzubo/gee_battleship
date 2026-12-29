# A user taking part in a match.
class Player < ApplicationRecord
  belongs_to :match
  belongs_to :user

  enum :result, { won: "won", lost: "lost" }

  scope :open, -> { where(result: nil) }
  scope :finished, -> { where.not(result: nil) }

  def opponent
    match.players.find { |player| player != self }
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
