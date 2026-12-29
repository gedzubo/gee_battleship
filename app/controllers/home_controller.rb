# Visitors see the welcome page, and logged-in users see the lobby.
class HomeController < ApplicationController
  allow_unauthenticated_access

  def show
    return unless authenticated?

    @online_users = User.online.where.not(id: Current.user.id).order(:username)
    render :lobby
  end
end
