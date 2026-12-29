# Forces the timing of a race: runs the block right after the first query that matches.
module AfterQuery
  def after_query(pattern)
    waiting = true
    @after_query = ActiveSupport::Notifications.subscribe("sql.active_record") do |event|
      if waiting && event.payload[:sql].match?(pattern)
        waiting = false
        yield
      end
    end
  end

  def teardown
    ActiveSupport::Notifications.unsubscribe(@after_query) if @after_query
    super
  end
end
