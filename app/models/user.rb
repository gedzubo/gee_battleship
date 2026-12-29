class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :live_connections, through: :sessions
  has_many :sent_invitations, class_name: "Invitation", foreign_key: :inviter_id, inverse_of: :inviter, dependent: :destroy
  has_many :received_invitations, class_name: "Invitation", foreign_key: :invitee_id, inverse_of: :invitee, dependent: :destroy
  # A match needs both players, so it goes too. This has to come before the players are deleted.
  before_destroy { Match.where(id: players.select(:match_id)).destroy_all }
  has_many :players, dependent: :destroy

  scope :online, -> { where(id: Session.where(id: LiveConnection.current.select(:session_id)).select(:user_id)) }

  normalizes :username, with: ->(username) { username.strip }

  validates :username, length: { in: 3..20 }, uniqueness: { case_sensitive: false }
  validates :username, format: { with: /\A[A-Za-z0-9_]+\z/, message: "can only use the letters A–Z, digits and underscores" }, allow_blank: true
  # has_secure_password checks the rest: that there is a password, and that it fits in 72 bytes.
  validates :password, length: { minimum: 8 }, allow_blank: true

  def online?
    live_connections.current.exists?
  end

  def in_match?
    players.open.exists?
  end
end
