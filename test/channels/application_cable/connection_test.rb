require "test_helper"

class ApplicationCable::ConnectionTest < ActionCable::Connection::TestCase
  test "connects with a session" do
    session = users(:alice).sessions.create!
    cookies.signed[:session_id] = session.id

    connect
    assert_equal session, connection.current_session
  end

  test "rejects a visitor" do
    assert_reject_connection { connect }
  end

  test "rejects a session that has ended" do
    session = users(:alice).sessions.create!
    cookies.signed[:session_id] = session.id
    session.destroy

    assert_reject_connection { connect }
  end

  test "rejects a session cookie that isn't signed" do
    cookies[:session_id] = users(:alice).sessions.create!.id

    assert_reject_connection { connect }
  end
end
