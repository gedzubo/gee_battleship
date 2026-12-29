# Updates the lobbies that people have open.
module Lobby
  MESSAGES = "lobby_messages"

  class << self
    def refresh_all
      Turbo::StreamsChannel.broadcast_refresh_to("lobbies")
    end

    def refresh(user)
      Turbo::StreamsChannel.broadcast_refresh_to(user)
    end

    # Flash messages would disappear when the lobby updates by itself. A message replaces an earlier one with the same id.
    def show_message(user, text, id:)
      Turbo::StreamsChannel.broadcast_append_to(user, target: MESSAGES, partial: "home/message", locals: { id:, text: })
    end

    def remove_message(user, id)
      Turbo::StreamsChannel.broadcast_remove_to(user, target: id)
    end

    # Takes the user to their match. The page handles "visit" in app/frontend/lib/visit.js.
    def leave_for(user, match)
      url = Rails.application.routes.url_helpers.match_path(match)
      Turbo::StreamsChannel.broadcast_action_to(user, action: :visit, attributes: { url: })
    end
  end
end
