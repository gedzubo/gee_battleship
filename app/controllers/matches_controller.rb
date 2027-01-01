class MatchesController < InertiaController
  def show
    player = Current.user.players.find_by!(match_id: params[:id])
    opponent = player.opponent.user

    render inertia: "matches/show", props: {
      id: player.match_id,
      opponent: InertiaRails.live(opponent, :online) { { username: opponent.username, online: opponent.online? } },
      result: InertiaRails.live(player.match, :result) { player.result },
      placement: InertiaRails.live(player.match, :placement) { placement(player) },
      # Shooting starts when the second fleet is locked, so this listens for that too.
      shooting: InertiaRails.live(streams: [ [ player.match, :placement ], [ player.match, :shots ] ]) { shooting(player) },
      rows: Grid::ROWS,
      columns: Grid::COLUMNS,
      fleet: Fleet.ship_types
    }
  end

  private
    # Never add the opponent's unsunk ships. Anything sent here can be read in the browser.
    def placement(player)
      {
        ready: player.ready?,
        opponentReady: player.opponent.ready?,
        ships: positions(player.ships)
      }
    end

    # Nothing until both fleets are locked. A shot says whether it hit, but not what. Only a sunk
    # ship is named.
    def shooting(player)
      return unless player.ready? && player.opponent.ready?

      {
        yourTurn: player.match.next_shooter == player,
        yourShots: results(player),
        opponentShots: results(player.opponent),
        sunkByYou: sunk_ships(player),
        sunkByOpponent: sunk_ships(player.opponent)
      }
    end

    def results(shooter)
      fleet = Fleet.new(shooter.opponent.ships)
      shooter.shots.map { |shot| { row: shot.row, column: shot.column, hit: fleet.hit_by?(shot) } }
    end

    def sunk_ships(shooter)
      positions(Fleet.new(shooter.opponent.ships).sunk_by(shooter.shots))
    end

    def positions(ships)
      ships.as_json(only: %i[ type row column direction ])
    end
end
