# Accounts

Step 2 of [V1](../../docs/roadmap/v1.md): people can sign up, log in and log out, so that the lobby and matches know who they are.

**Done when** two people can sign up in separate browsers, each sees their own username on both kinds of page, and logging out ends only that browser's session.

## What people see

- **Visitors** can open the home page, sign-up and login. Any other page sends them to login, then on to the page they asked for.
- **Signing up** takes a username and the password twice, and logs the user in straight away.
- **After signing up or logging in**, users go to the page they first asked for, or otherwise home. The lobby replaces home as the destination in step 3.
- **The header**, at the top right, shows "Sign up" and "Log in" to visitors, except on those two pages. Logged-in users see their username and "Log out" there instead, on Hotwire and Vue pages.

## Decisions

| Decision | Why |
|---|---|
| Username and password, no email address | V1 sends no email and isn't deployed, so an address would be personal data with no use. |
| Remove the generated password reset | It needs email, which V1 leaves out. Until then, reset a password from the Rails console. |
| Usernames have 3 to 20 characters: A–Z in either case, digits and underscores | They fit in the lobby and header. SQLite's built-in case-insensitive matching covers only A–Z. |
| Show usernames as typed, but ignore case for uniqueness and login | "Gediminas" and "gediminas" would be easy to confuse. |
| The database enforces unique usernames too | Two sign-ups at the same moment can both pass the model's check. |
| Passwords have at least 8 characters and at most 72 bytes, with no other rules | 72 bytes is a `bcrypt` limit. |
| Ask for the password twice at sign-up | A typo can't be fixed by email. |
| Sessions last until logout, and a user can have several | This is what the generator does, and it suits a game that runs locally. |
| Logging out closes that session's WebSocket connections, and no others | Otherwise another open tab stays connected, and the user would still appear online. |
| Login and sign-up each allow 10 attempts per IP address every 3 minutes | The generator's limit for login, reused for sign-up. |
| A failed login says "Wrong username or password" | It doesn't reveal which was wrong. Sign-up does have to say when a name is taken. |
| Say "sign up", "log in" and "log out" | The generator says "sign in", which is easy to confuse with "sign up". |
| Put "Log in" and "Sign up" at the top right of the header, not on the home page | People commonly look there, and it stays put when the home page changes. |
| "Log in" is the solid button in the corner, with "Sign up" outlined to its left | People sign up once but log in many times. Wikipedia and Codeberg also put login last. Sites that put sign-up last, such as GitHub, are trying to attract new customers. |
| Keep the class name `Session` | It is the Rails convention. The glossary separates it from a match. |

## Not included

- Changing a username or password, or deleting an account. Deletion also has to wait for a decision on how finished matches show a deleted opponent.
- Email addresses and password reset.
- Showing who is online, which is step 3. A user can be connected from several places, so "online" will mean at least one connection.
