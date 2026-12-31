class MatchesController < InertiaController
  def show
    player = Current.user.players.find_by!(match_id: params[:id])
    opponent = player.opponent.user

    render inertia: "matches/show", props: {
      id: player.match_id,
      opponent: InertiaRails.live(opponent, :online) { { username: opponent.username, online: opponent.online? } },
      result: InertiaRails.live(player.match, :result) { player.result },
      rows: Grid::ROWS,
      columns: Grid::COLUMNS,
      fleet: Fleet.ships
    }
  end
end
