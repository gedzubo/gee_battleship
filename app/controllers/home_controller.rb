# Visitors see the welcome page, and logged-in users see the lobby.
class HomeController < ApplicationController
  allow_unauthenticated_access

  def show
    return unless authenticated?

    @open_player = Current.user.players.open.first
    @finished_players = Current.user.players.finished.includes(match: { players: :user }).order("matches.finished_at DESC").references(:matches)
    online_users = User.online.where.not(id: Current.user.id).order(:username)
    ids_in_match = Player.open.where(user: online_users).pluck(:user_id)
    @users_in_match, @available_users = online_users.partition { |user| ids_in_match.include?(user.id) }
    @received_invitations = Current.user.received_invitations.includes(:inviter).order(:created_at)
    @sent_invitations = Current.user.sent_invitations.includes(:invitee).order(:created_at)
    render :lobby
  end
end
