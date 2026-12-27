class Session < ApplicationRecord
  belongs_to :user

  after_destroy_commit :close_connections

  private
    # An open WebSocket doesn't notice that its session has ended. The browser is told not to
    # reconnect, because it would only be rejected.
    def close_connections
      ActionCable.server.remote_connections.where(current_session: self).disconnect(reconnect: false)
    end
end
