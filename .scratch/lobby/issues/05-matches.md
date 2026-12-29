# Start a match, and end it by resigning

Status: resolved
Blocked by: 04

## Why

Accepting an invitation has to lead somewhere, and players need a way out so that they can play again.

## Notes

- Accept in one transaction: create the match and its two players, then remove every pending invitation of both users.
- Let the database enforce one open match per user, for example with a unique index on players that covers only open matches. Two acceptances can arrive at the same moment.
- The match page is a Vue page and uses live props. It replaces the "Try the grid" example. "Try real time" stays on the welcome page until chat replaces it.

## Done when

- [x] Accepting creates the match, takes both players to it, and cancels their other invitations in everyone's lobby
- [x] Accepting works while the inviter is offline, and they find the match in their lobby later
- [x] Inviting someone who has already invited you starts the match
- [x] A user can never have two open matches, even with simultaneous acceptances
- [x] Users in a match are listed last, marked "In a match", and can't be invited. During your own match, no "Invite" buttons are shown.
- [x] The match page shows the opponent, whether they are online, with the green or grey circle, updating live, and an empty grid
- [x] "Resign" asks for confirmation, and then both players see the result without a refresh
- [x] The lobby shows the open match first and finished matches last, newest first, with a link to each
- [x] Anyone other than the two players gets a "not found" page
- [x] The Vue example page, its route and its tests are gone
- [x] `bin/ci` passes
