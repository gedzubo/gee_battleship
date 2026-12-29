class Session < ApplicationRecord
  belongs_to :user
  has_many :live_connections, dependent: :delete_all

  after_destroy_commit :close_connections, :announce_departure

  private
    # An open WebSocket doesn't notice that its session has ended. The browser is told not to
    # reconnect, because it would only be rejected.
    def close_connections
      ActionCable.server.remote_connections.where(current_session: self).disconnect(reconnect: false)
    end

    def announce_departure
      LiveConnection.announce_change(user) unless user.online?
    end
end
