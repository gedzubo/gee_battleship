class ShotsController < InertiaController
  def create
    player = Current.user.players.find_by!(match_id: params[:match_id])

    if player.shoot(**shot_params)
      redirect_to match_path(player.match), status: :see_other
    else
      redirect_to match_path(player.match), status: :see_other, inertia: { errors: { shot: player.errors[:base].first } }
    end
  end

  private
    def shot_params
      params.expect(shot: %i[ row column ]).to_h.symbolize_keys.reverse_merge(row: nil, column: nil)
    end
end
