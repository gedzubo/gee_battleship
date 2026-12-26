# Temporary: a handwritten channel, to compare with live props. Removed once chat exists.
class ExampleChannel < ApplicationCable::Channel
  def subscribed
    stream_from "example"
  end

  def speak(data)
    text = data["text"].to_s.strip.first(200)
    ActionCable.server.broadcast("example", { text: }) if text.present?
  end
end
