class FleetsController < InertiaController
  def create
    player = Current.user.players.find_by!(match_id: params[:match_id])

    if player.get_ready(fleet_params)
      redirect_to match_path(player.match), status: :see_other
    else
      redirect_to match_path(player.match), status: :see_other, inertia: { errors: { fleet: player.errors[:base].first } }
    end
  end

  private
    def fleet_params
      params.expect(ships: [ %i[ type row column direction ] ])
    end
end
