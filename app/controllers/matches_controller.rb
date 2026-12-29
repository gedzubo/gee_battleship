class MatchesController < InertiaController
  def show
    player = Current.user.players.find_by!(match_id: params[:id])
    opponent = player.opponent.user

    render inertia: "matches/show", props: {
      id: player.match_id,
      opponent: InertiaRails.live(opponent, :online) { { username: opponent.username, online: opponent.online? } },
      result: InertiaRails.live(player.match, :result) { player.result },
      rows: ("A".."J").to_a,
      columns: (1..10).to_a
    }
  end
end
