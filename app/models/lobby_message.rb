# Short messages in a user's open lobbies. Flash messages would disappear when the lobby updates by itself.
module LobbyMessage
  TARGET = "lobby_messages"

  # A message replaces an earlier one with the same id.
  def self.show_to(user, text, id:)
    Turbo::StreamsChannel.broadcast_append_to(user, target: TARGET, partial: "home/message", locals: { id:, text: })
  end

  def self.remove_from(user, id)
    Turbo::StreamsChannel.broadcast_remove_to(user, target: id)
  end
end
