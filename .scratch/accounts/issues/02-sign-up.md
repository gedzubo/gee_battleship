# Sign up

Status: ready-for-agent
Blocked by: 01

## Why

The generator doesn't include sign-up.

## Done when

- [ ] A visitor can sign up with a username and a password entered twice
- [ ] They are logged in straight away, and go to the page they first asked for or otherwise home
- [ ] Mistakes are shown next to their fields, and the username stays filled in
- [ ] A taken username shows the same message even when two people sign up with it at the same moment
- [ ] The 11th sign-up attempt within 3 minutes is refused with a message
- [ ] The header shows "Sign up" as the solid button to visitors, with "Log in" now outlined next to it. Both are hidden on the sign-up and login pages, which link to each other instead.
- [ ] Logged-in users who open sign-up or login are sent home
- [ ] The page follows `docs/design.md`
- [ ] `bin/ci` passes
