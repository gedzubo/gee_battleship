# Every logged-in page subscribes to this. It asks whether the page is still there, and the page replies.
# Action Cable's own ping isn't enough, because browsers don't answer it.
class HeartbeatChannel < ApplicationCable::Channel
  periodically :ask, every: 10.seconds
  periodically :delete_expired, every: 2.seconds

  def subscribed
    # The Back button can bring back a page from before someone else logged in.
    return reject unless params[:session_id] == current_session.id.to_s

    @live_connection = LiveConnection.open(current_session)
  end

  def unsubscribed
    @live_connection&.close
  end

  def reply
    @live_connection.keep_open
  end

  private
    def ask
      transmit({})
    end

    # Pages that show who is online are connected themselves, so they notice when others leave.
    def delete_expired
      # Every open page does this, which would flood the development log.
      Rails.logger.silence { LiveConnection.delete_expired }
    end
end
