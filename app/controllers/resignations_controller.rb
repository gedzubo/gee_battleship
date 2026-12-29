class ResignationsController < InertiaController
  def create
    player = Current.user.players.find_by!(match_id: params[:match_id])
    player.resign
    redirect_to match_path(player.match), status: :see_other
  end
end
