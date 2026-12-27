module ApplicationCable
  # Belongs to a session, not a user, so that logging out in one browser leaves the user's others connected.
  class Connection < ActionCable::Connection::Base
    identified_by :current_session

    def connect
      self.current_session = Session.find_by(id: cookies.signed[:session_id]) || reject_unauthorized_connection
    end
  end
end
