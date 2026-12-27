# Sign up

Status: resolved
Blocked by: 01

## Why

The generator doesn't include sign-up.

## Done when

- [x] A visitor can sign up with a username and a password entered twice
- [x] They are logged in straight away, and go to the page they first asked for or otherwise home
- [x] Mistakes are shown next to their fields, and the username stays filled in
- [x] A taken username shows the same message even when two people sign up with it at the same moment
- [x] The 11th sign-up attempt within 3 minutes is refused with a message
- [x] The header shows visitors an outlined "Sign up" to the left of the solid "Log in". Both are hidden on the sign-up and login pages, which link to each other instead.
- [x] Logged-in users who open sign-up or login are sent home
- [x] The page follows `docs/design.md`
- [x] `bin/ci` passes
