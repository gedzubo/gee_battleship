class MatchesController < InertiaController
  def show
    player = Current.user.players.find_by!(match_id: params[:id])
    opponent = player.opponent.user

    render inertia: "matches/show", props: {
      id: player.match_id,
      opponent: InertiaRails.live(opponent, :online) { { username: opponent.username, online: opponent.online? } },
      result: InertiaRails.live(player.match, :result) { player.result },
      placement: InertiaRails.live(player.match, :placement) { placement(player) },
      rows: Grid::ROWS,
      columns: Grid::COLUMNS,
      fleet: Fleet.ship_types
    }
  end

  private
    # Never add the opponent's ships. Anything sent here can be read in the browser.
    def placement(player)
      {
        ready: player.ready?,
        opponentReady: player.opponent.ready?,
        ships: player.ships.as_json(only: %i[ type row column direction ])
      }
    end
end
