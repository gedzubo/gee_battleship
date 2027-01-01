class MatchesController < InertiaController
  def show
    player = Current.user.players.find_by!(match_id: params[:id])
    opponent = player.opponent.user
    match = player.match

    render inertia: "matches/show", props: {
      id: player.match_id,
      opponent: InertiaRails.live(opponent, :online) { { username: opponent.username, online: opponent.online? } },
      # Inertia refreshes each live prop at most once a second by default. A page could then show
      # the result before the shot that caused it, so these don't wait.
      result: InertiaRails.live(match, :result, throttle: 0) { result(player) },
      # The end of the match reveals the opponent's fleet, so this listens for that too.
      placement: InertiaRails.live(streams: [ [ match, :placement ], [ match, :result ] ], throttle: 0) { placement(player) },
      # Shooting starts when the second fleet is locked, and the last shot ends the match.
      shooting: InertiaRails.live(streams: [ [ match, :placement ], [ match, :shots ], [ match, :result ] ], throttle: 0) { shooting(player) },
      rows: Grid::ROWS,
      columns: Grid::COLUMNS,
      fleet: Fleet.ship_types
    }
  end

  private
    def result(player)
      { won: player.won?, endedBy: player.match.ended_by } if player.match.finished_at?
    end

    # Never add the opponent's unsunk ships while the match is open. Anything sent here can be
    # read in the browser.
    def placement(player)
      {
        ready: player.ready?,
        opponentReady: player.opponent.ready?,
        ships: positions(player.ships),
        opponentShips: player.match.finished_at? ? positions(player.opponent.ships) : []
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
      shooter.shots.map { |shot| { number: shot.number, row: shot.row, column: shot.column, hit: fleet.hit_by?(shot) } }
    end

    def sunk_ships(shooter)
      positions(Fleet.new(shooter.opponent.ships).sunk_by(shooter.shots))
    end

    def positions(ships)
      ships.as_json(only: %i[ type row column direction ])
    end
end
