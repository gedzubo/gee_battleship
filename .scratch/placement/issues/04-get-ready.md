# Lock the fleet with "Ready"

Status: ready-for-agent
Blocked by: 01

## Why

The server has to check and keep each fleet before shooting can start.

## Notes

- Keep the rules in a plain Ruby class, and run the shared example fleets against it.
- Save the ships and the time the player got ready in one transaction. Lock the match, because the opponent may get ready or resign at the same moment.
- Let the database refuse duplicate ship types, unknown directions and positions outside 1–10.
- Send the fleet with Inertia, and show its errors on the page.
- Use live props for the ready states. A player's page never receives the opponent's ships.

## Done when

- [ ] "Ready" is available once all five ships are placed, and locks the fleet
- [ ] The fleet is still there after a refresh, and the player's other tabs show it too
- [ ] The opponent sees "Alice is ready" live, and both see when both fleets are ready
- [ ] The server refuses invalid fleets, a second fleet, a fleet for a finished match, and one from anyone but the two players
- [ ] After a refusal, the ships stay in place and an error message appears
- [ ] A test proves that the opponent's ships are never in the page data
- [ ] `bin/ci` passes
