# Tells open lobbies to fetch themselves again when something changes.
class LobbyChannel < Turbo::StreamsChannel
  def subscribed
    super
    # Something may have changed while the page was loading, or while it was disconnected.
    transmit helpers.turbo_stream_refresh_tag unless subscription_rejected?
  end

  private
    def helpers = ApplicationController.helpers
end
