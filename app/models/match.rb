class Match < ApplicationRecord
  has_many :players, dependent: :destroy

  after_commit -> { Lobby.refresh_all }, on: %i[ create update destroy ]

  # Raises ActiveRecord::RecordNotUnique if either user already has an open match.
  def self.start(*users)
    transaction do
      create!(players: users.map { |user| Player.new(user:) }).tap { Invitation.involving(users).delete_all }
    end
  end
end
