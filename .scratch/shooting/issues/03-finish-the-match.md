# Finish the match

Status: ready-for-agent
Blocked by: 02

## Why

Until now, a match could only end by resigning.

## Notes

- Save the result in the same transaction as the last shot.
- Save how the match ended, and mark existing finished matches as resigned.

## Done when

- [ ] Sinking the last ship ends the match, and both players see who won and how
- [ ] Both fleets are revealed once the match is over, and never before
- [ ] A match that ended by resigning still says so, also when it ended during placement
- [ ] Both players can start another match
- [ ] `bin/ci` passes
