# One open page's WebSocket. A user is online while any of their connections hasn't expired.
class LiveConnection < ApplicationRecord
  TIME_TO_REPLY = 25.seconds
  # Long enough to refresh or change page without appearing to leave.
  TIME_TO_RETURN = 5.seconds

  belongs_to :session

  scope :current, -> { where("expires_at > ?", Time.current) }
  scope :expired, -> { where(expires_at: ..Time.current) }

  class << self
    def open(session)
      new(id: SecureRandom.uuid, session:).tap(&:keep_open)
    end

    def delete_expired
      return if expired.none?

      # Deleting inside the transaction means that only one caller announces each departure.
      users = transaction do
        # Look once, because more can expire at any moment, and they have to be announced too.
        connections = where(id: expired.pluck(:id))
        User.where(id: Session.where(id: connections.select(:session_id)).select(:user_id)).to_a.tap { connections.delete_all }
      end
      users.each { |user| announce_change(user) unless user.online? }
    end

    # Updates every lobby, and the user's match page on their opponent's screen.
    def announce_change(user)
      Lobby.refresh_all
      InertiaRails.broadcast(user, :online)
    end
  end

  # Also brings back a connection that had expired, such as after a laptop wakes up.
  def keep_open
    # In a transaction, so that delete_expired can't announce a departure in between.
    was_online = transaction do
      session.user.online?.tap { self.class.upsert({ id:, session_id:, expires_at: TIME_TO_REPLY.from_now }) }
    end
    self.class.announce_change(session.user) unless was_online
  rescue ActiveRecord::InvalidForeignKey
    # The user has logged out, so there is nothing to keep open.
  end

  def close
    self.class.where(id:).update_all(expires_at: TIME_TO_RETURN.from_now)
  end
end
