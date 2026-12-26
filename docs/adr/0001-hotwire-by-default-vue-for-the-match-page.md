# Hotwire by default, Vue for the match page

The app deliberately uses two frontend approaches. Pages use Hotwire (Turbo and Stimulus) by default, including the lobby, whose lists of players and invitations suit Turbo Streams. The match page uses Vue through Inertia, because dragging and rotating ships with live feedback needs a lot of browser-side state. Trying both in one app is also a goal of the project.

## Considered options

- **Hotwire everywhere**: simpler, and enough for shooting and chat, but awkward for ship placement.
- **Vue everywhere**: consistent, but overkill for forms and live lists, and it would leave little room to try Hotwire.

## Consequences

- Turbo and Inertia both take over page navigation, so they never share a page. Each side has its own layout and JavaScript entry file, and moving between them is a full page load.
- Shooting and chat use Vue because they share the match page with placement.
