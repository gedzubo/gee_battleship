# Gee Battleship

A two-player game of Battleship, in which each player tries to sink the other's hidden ships.

## Language

**Match**:
One contest of Battleship between two players. It stays open while either player is offline, and ends when a fleet is sunk or a player resigns.
_Avoid_: Game, session, room

**User**:
A person with an account, whether or not they are in a match.
_Avoid_: Account, member

**Session**:
A user's login in one browser. It starts when they sign up or log in, and ends when they log out. A user can have several at once.
_Avoid_: Using it for a match

**Player**:
A user taking part in a particular match. Each match has exactly two.
_Avoid_: Participant

**Opponent**:
The other player in the same match.
_Avoid_: Enemy

**Online**:
The state of a user who is connected in at least one browser. A connection lost for only a few seconds doesn't count as leaving, but logging out does.
_Avoid_: Active, logged in

**Invitation**:
One user's request for another to play a match. It stays until it is accepted, declined or cancelled, even if either user goes offline. The match exists only once the invitation is accepted, and inviting someone who has already invited you accepts theirs.
_Avoid_: Challenge, request

**Lobby**:
Where users see who is online, handle invitations and find their matches.

**Placement**:
The first part of a match, in which both players arrange their fleets at the same time. It ends when both are ready.
_Avoid_: Setup, deployment

**Ready**:
The state of a player who has finished placing their fleet and locked it. Shooting starts once both players are ready.

**Resign**:
To end an open match early, giving the opponent the win.
_Avoid_: Quit, forfeit, surrender

**Chat**:
The text conversation between the two players of one match.

**Grid**:
A player's own 10×10 area of cells, where their fleet is placed and their opponent's shots land.
_Avoid_: Board, map, ocean

**Cell**:
One position on a grid, named by row letter and column number, such as B7.
_Avoid_: Square, tile

**Ship**:
A straight horizontal or vertical run of cells on a grid. Ships may touch but never overlap.
_Avoid_: Boat, piece

**Fleet**:
A player's five ships: Carrier (5 cells), Battleship (4), Cruiser (3), Submarine (3) and Destroyer (2).
_Avoid_: Navy

**Turn**:
A player's opportunity to take exactly one shot, after which play passes to the opponent.
_Avoid_: Round, move

**Shot**:
A player's choice of one cell on the opponent's grid to attack.
_Avoid_: Attack, guess, strike

**Hit**:
A shot at a cell occupied by a ship.

**Miss**:
A shot at a cell with no ship.

**Sunk**:
The state of a ship once every one of its cells has been hit.
_Avoid_: Destroyed, dead
