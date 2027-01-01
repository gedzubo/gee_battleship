# Finish the match

Status: resolved
Blocked by: 02

## Why

Until now, a match could only end by resigning.

## Notes

- Save the result in the same transaction as the last shot.
- Save how the match ended, and mark existing finished matches as resigned.

## Done when

- [x] Sinking the last ship ends the match, and both players see who won and how
- [x] Both fleets are revealed once the match is over, and never before
- [x] A match that ended by resigning still says so, also when it ended during placement
- [x] Both players can start another match
- [x] `bin/ci` passes
