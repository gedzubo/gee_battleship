import { expect, test } from 'vitest'
import type { PlacedShip, Shooting } from '~/lib/fleet'
import { matchStatus, type Result } from '~/lib/match_status'
import { fleet } from '../fleet'

const cruiser: PlacedShip = { type: 'cruiser', row: 2, column: 1, direction: 'horizontal' }
const noShots: Shooting = {
  yourTurn: true,
  yourShots: [],
  opponentShots: [],
  sunkByYou: [],
  sunkByOpponent: [],
}

function status({ shooting = null as Shooting | null, result = null as Result | null, ...ready }) {
  const placement = { ready: true, opponentReady: true, ships: [cruiser], opponentShips: [] }
  return matchStatus({
    opponent: { username: 'Bob' },
    result,
    placement: { ...placement, ...ready },
    shooting,
    rows: ['A', 'B'],
    columns: [1, 2, 3],
    fleet,
  })
}

test.each([
  [false, false, 'place', 'Press Ready when they are all on the grid.'],
  [false, true, 'place', 'Bob is ready and waiting for you.'],
  [true, false, 'wait', 'Your fleet is locked. Bob is still placing ships.'],
])('placement: you ready %s, opponent ready %s', (ready, opponentReady, kind, detail) => {
  expect(status({ ready, opponentReady })).toMatchObject({ kind, detail })
})

test('says who shoots first', () => {
  expect(status({ shooting: noShots })).toEqual({
    kind: 'shoot',
    title: 'Your turn',
    detail: "You shoot first. Choose a cell on Bob's grid.",
  })
  expect(status({ shooting: { ...noShots, yourTurn: false } })).toEqual({
    kind: 'wait',
    title: 'Waiting for Bob',
    detail: 'Bob shoots first.',
  })
})

const shot = { row: 2, column: 1, number: 2 }
const earlier = [{ row: 1, column: 1, number: 1, hit: false }]

test.each([
  [false, [], 'Bob shot at B1 and missed.'],
  [true, [], 'Bob shot at B1 and hit your Cruiser.'],
  [true, [cruiser], 'Bob shot at B1 and sank your Cruiser.'],
])("describes the opponent's latest shot: hit %s", (hit, sunkByOpponent, detail) => {
  const opponentShots = [{ ...shot, hit }]
  const shooting = { ...noShots, yourShots: earlier, opponentShots, sunkByOpponent }
  expect(status({ shooting }).detail).toBe(detail)
})

test.each([
  [false, [], 'You shot at B1 and missed.'],
  [true, [], 'You shot at B1 and hit a ship.'],
  [true, [cruiser], 'You shot at B1 and sank the Cruiser.'],
])('describes your latest shot: hit %s', (hit, sunkByYou, detail) => {
  const yourShots = [{ ...shot, hit }]
  const shooting = { ...noShots, yourTurn: false, yourShots, opponentShots: earlier, sunkByYou }
  expect(status({ shooting }).detail).toBe(detail)
})

test.each<[Result, string, string]>([
  [{ won: true, endedBy: 'resignation' }, 'You won!', 'Bob resigned.'],
  [{ won: false, endedBy: 'resignation' }, 'You lost', 'You resigned.'],
  [{ won: true, endedBy: 'sunk_fleet' }, 'You won!', "You sank Bob's fleet."],
  [{ won: false, endedBy: 'sunk_fleet' }, 'You lost', 'Bob sank your fleet.'],
])('says how the match ended: %j', (result, title, detail) => {
  expect(status({ shooting: noShots, result })).toMatchObject({ title, detail })
})
