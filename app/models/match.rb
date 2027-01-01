class Match < ApplicationRecord
  has_many :players, dependent: :destroy
  has_many :shots, -> { order(:number) }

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
end
