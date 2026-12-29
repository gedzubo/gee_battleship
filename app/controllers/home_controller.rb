# Visitors see the welcome page, and logged-in users see the lobby.
class HomeController < ApplicationController
  allow_unauthenticated_access

  def show
    return unless authenticated?

    @online_users = User.online.where.not(id: Current.user.id).order(:username)
    @received_invitations = Current.user.received_invitations.includes(:inviter).order(:created_at)
    @sent_invitations = Current.user.sent_invitations.includes(:invitee).order(:created_at)
    render :lobby
  end
end
