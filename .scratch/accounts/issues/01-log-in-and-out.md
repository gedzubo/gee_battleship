# Log in and log out

Status: resolved

## Why

Everything after this needs to know who the user is.

## Notes

- Start from `bin/rails generate authentication`, then change email addresses to usernames. Give the column SQLite's `NOCASE` collation, so the unique index and login both ignore case.
- The generator also makes WebSocket connections require a logged-in user. Ticket 03 builds on that.
- The generator locks every page, so the existing tests for the two demo pages need to log in first.
- `bin/ci` runs the seeds in the test environment, where they must create nothing.

## Done when

- [x] A user can log in, in any mix of upper and lower case, and log out
- [x] The model and the database both reject a duplicate username that differs only in case
- [x] The model enforces the username and password rules in the spec
- [x] A failed login says "Wrong username or password"
- [x] The 11th login attempt within 3 minutes is refused with a message
- [x] Home is public, and both demo pages send visitors to login and then back
- [x] The header shows the username and "Log out" on Hotwire and Vue pages
- [x] The header shows "Log in" to visitors, at the top right
- [x] Both layouts show flash messages
- [x] The login page follows `docs/design.md`
- [x] No password reset code, routes, emails or tests remain
- [x] `bin/rails db:seed` creates two users in development only, can be run again safely, and the README gives their login details
- [x] `bin/ci` passes
