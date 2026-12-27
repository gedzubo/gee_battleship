module ApplicationCable
  class Channel < ActionCable::Channel::Base
    private
      def current_user
        current_session.user
      end
  end
end
