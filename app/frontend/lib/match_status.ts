import { shipAt, type PlacedShip, type Shooting, type ShipType } from '~/lib/fleet'

export type Result = { won: boolean; endedBy: 'resignation' | 'sunk_fleet' }

export type Placement = {
  ready: boolean
  opponentReady: boolean
  ships: PlacedShip[]
  opponentShips: PlacedShip[]
}

type Match = {
  opponent: { username: string }
  result: Result | null
  placement: Placement
  shooting: Shooting | null
  rows: string[]
  columns: number[]
  fleet: ShipType[]
}

export type Status = {
  kind: 'place' | 'shoot' | 'wait' | 'won' | 'lost'
  title: string
  detail: string
}

// What the player most needs to know now: whether to act, and what just happened.
export function matchStatus(match: Match): Status {
  const { result, placement, shooting } = match
  const { username } = match.opponent

  if (result) {
    const loser = result.won ? username : 'You'
    const detail =
      result.endedBy === 'resignation'
        ? `${loser} resigned.`
        : result.won
          ? `You sank ${username}'s fleet.`
          : `${username} sank your fleet.`
    return result.won
      ? { kind: 'won', title: 'You won!', detail }
      : { kind: 'lost', title: 'You lost', detail }
  }

  if (shooting) {
    const news = latestShot(match, shooting)
    return shooting.yourTurn
      ? {
          kind: 'shoot',
          title: 'Your turn',
          detail: news ?? `You shoot first. Choose a cell on ${username}'s grid.`,
        }
      : {
          kind: 'wait',
          title: `Waiting for ${username}`,
          detail: news ?? `${username} shoots first.`,
        }
  }

  if (placement.ready) {
    return {
      kind: 'wait',
      title: `Waiting for ${username}`,
      detail: `Your fleet is locked. ${username} is still placing ships.`,
    }
  }
  return {
    kind: 'place',
    title: 'Place your ships',
    detail: placement.opponentReady
      ? `${username} is ready and waiting for you.`
      : 'Press Ready when they are all on the grid.',
  }
}

function latestShot(match: Match, shooting: Shooting) {
  const yours = shooting.yourShots.at(-1)
  const theirs = shooting.opponentShots.at(-1)
  const isYours = (yours?.number ?? 0) > (theirs?.number ?? 0)
  const shot = isYours ? yours : theirs
  if (!shot) return null

  const cell = `${match.rows[shot.row - 1]}${match.columns[shot.column - 1]}`
  const start = `${isYours ? 'You' : match.opponent.username} shot at ${cell} and`
  if (!shot.hit) return `${start} missed.`

  const sunk = shipAt(shot, isYours ? shooting.sunkByYou : shooting.sunkByOpponent, match.fleet)
  // The opponent's ships are only known once they are sunk.
  const ship = sunk ?? (isYours ? undefined : shipAt(shot, match.placement.ships, match.fleet))
  const name = match.fleet.find(({ type }) => type === ship?.type)?.name
  if (!name) return `${start} hit a ship.`

  return `${start} ${sunk ? 'sank' : 'hit'} ${isYours ? 'the' : 'your'} ${name}.`
}
