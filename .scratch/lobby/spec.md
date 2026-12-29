# Lobby and invitations

Step 3 of [V1](../../docs/roadmap/v1.md): people can see who is online, invite each other and start a match.

**Done when** two people in separate browsers can see each other come online, start a match through an invitation, and end it by resigning, all without refreshing a page.

## What people see

- **The lobby** is at `/` for logged-in users. Visitors still see the welcome page there. From top to bottom, it shows:
  1. Your open match, with "Go to match"
  2. Invitations: received ones with "Accept" and "Decline", sent ones with "Cancel"
  3. Other online users: first those you can invite, then those marked "In a match", each group in alphabetical order
  4. Finished matches, newest first, with the opponent, the date and whether you won or lost
- **Inviting** is possible while neither user has an open match. The "Invite" buttons are hidden during your own match. Someone who has already invited you has "Accept" instead.
- **When an invitation is accepted**, both players go to the match. The inviter's open lobby tabs move by themselves. An inviter who is offline finds the match in the lobby later.
- **When an invitation is declined**, the inviter sees "Bob declined your invitation" if the lobby is open, and can invite Bob again.
- **The match page** shows the opponent's name, whether they are online, an empty grid and "Resign", which asks for confirmation. Placement comes in step 4.
- **After a resignation**, both players stay on the page and see the result, such as "Alice resigned. You won.", with "Back to lobby". The finished list opens the same page.
- **Logging out** covers the user's other open tabs in that browser with "You have logged out" and a "Log in" button.

## Who is online

A user is online while at least one of their connections counts. A connection stops counting when:

| What happens | Offline after |
|---|---|
| The user logs out | Immediately |
| The tab closes or the page changes | 5 seconds, unless the user reconnects first |
| The network drops, the laptop sleeps or the server crashes | 25 seconds without a reply to the heartbeat |

The heartbeat goes both ways: every 10 seconds the server asks over the WebSocket, and the browser replies.

## Decisions

| Decision | Why |
|---|---|
| Move resigning here from step 5 | Without it, nobody could leave their first match, and the finished list would stay empty. |
| Combine the closing of the socket with a two-way heartbeat | A closed socket is noticed fastest, but a lost network may never close it. Action Cable's own ping only tells the browser that the server is there. |
| The server asks and the browser replies, instead of the browser reporting on a timer | Browsers slow down timers in background tabs, in Chrome to as little as once a minute. |
| Don't use `sendBeacon` | It isn't reliable on its own, and adds little when there is already a socket. |
| Keep connections in the database, with the time of the last reply | Old rows expire by themselves after a crash, and it works with several server processes. |
| Wait 5 seconds after a connection closes | Refreshing or changing page would otherwise make the user flicker in everyone's list. |
| No "away" status: a background tab counts as online | People switch tabs while waiting for an opponent, and should stay invitable. |
| An invitation can be accepted while the inviter is offline | Matches survive a player going offline anyway. |
| Inviting someone who has already invited you accepts their invitation | Both want to play. This covers two people inviting each other at the same moment. |
| Move the inviter to the match automatically | They asked for it, and the lobby holds no unfinished work. Online Go Server and Chess.com also start the game on acceptance. |
| Don't limit repeated invitations | It can wait until it is a real problem. |
| Only a match's two players can open its page | Watching matches isn't part of V1. |

## Not included

- Ship placement and shooting, which are steps 4 and 5.
- Notifications outside the lobby.
- Telling an inviter about an invitation that was declined while their lobby was closed. It is simply gone.
