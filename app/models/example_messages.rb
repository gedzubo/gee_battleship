# Temporary: keeps messages in memory until the server restarts. Removed once chat exists.
class ExampleMessages
  @messages = []
  @lock = Mutex.new

  class << self
    def all = @lock.synchronize { @messages.dup }
    def add(text) = @lock.synchronize { @messages << text }
    def clear = @lock.synchronize { @messages.clear }
  end
end
