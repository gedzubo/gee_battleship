class Match < ApplicationRecord
  has_many :players, dependent: :destroy
  has_many :shots, -> { order(:number) }

  enum :ended_by, { resignation: "resignation", sunk_fleet: "sunk_fleet" }, prefix: true

  after_commit -> { Lobby.refresh_all }, on: %i[ create update destroy ]

  # Raises ActiveRecord::RecordNotUnique if either user already has an open match.
  def self.start(*users)
    transaction do
      create!(players: users.map { |user| Player.new(user:) }).tap { Invitation.involving(users).delete_all }
    end
  end

  # The player whose turn it is. Nobody, unless both fleets are locked and the match is open.
  def next_shooter
    first = players.find(&:shoots_first?)
    return if first.nil? || finished_at?

    shots.size.even? ? first : first.opponent
  end

  # Call this while the match is locked, so that it can't end twice.
  def finish(winner:, ended_by:)
    players.each { |player| player.update!(result: player == winner ? :won : :lost) }
    update!(finished_at: Time.current, ended_by:)
  end
end
