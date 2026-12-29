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
        User.where(id: Session.where(id: expired.select(:session_id)).select(:user_id)).to_a.tap { expired.delete_all }
      end
      users.each { |user| announce_change unless user.online? }
    end

    # Tells open pages to fetch the list of online users again.
    def announce_change
      Turbo::StreamsChannel.broadcast_refresh_to("online_users")
    end
  end

  # Also brings back a connection that had expired, such as after a laptop wakes up.
  def keep_open
    was_online = session.user.online?
    self.class.upsert({ id:, session_id:, expires_at: TIME_TO_REPLY.from_now })
    self.class.announce_change unless was_online
  rescue ActiveRecord::InvalidForeignKey
    # The user has logged out, so there is nothing to keep open.
  end

  def close
    self.class.where(id:).update_all(expires_at: TIME_TO_RETURN.from_now)
  end
end
