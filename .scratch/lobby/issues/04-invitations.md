# Send, decline and cancel invitations

Status: ready-for-agent
Blocked by: 02

## Why

Both users have to agree before a match starts. Accepting comes in ticket 05, with matches.

## Notes

- The server checks every rule, because a page can be out of date by the time someone clicks.
- Delete an invitation once it has been declined or cancelled. Nothing needs its history.
- The lobby refreshes itself on connecting and after every change, which removes flash messages. Messages here have to survive that.

## Done when

- [ ] Each invitation shows whether the other user is online, with the green or grey circle
- [ ] A user can invite another online user, and have several invitations pending
- [ ] Both lobbies show the invitation without a refresh, and still show it after either user goes offline and returns
- [ ] The inviter can cancel, and the invited user can decline
- [ ] An inviter with the lobby open sees who declined, and can invite them again
- [ ] The model and the database both reject a second invitation from the same user to the same person
- [ ] Users can't invite themselves or someone offline, or act on other people's invitations
- [ ] Clicking a button for an invitation that is already gone shows a message, not an error page
- [ ] `bin/ci` passes
