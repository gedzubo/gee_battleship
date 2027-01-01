# Design guidelines

The look is plain black and white: thin borders, no shadows, plenty of space.

## Tools

| Tool | Use it for |
|---|---|
| [daisyUI](https://daisyui.com/components/) | Components, such as `btn` and `card`. The theme is `lofi`. |
| [Tailwind CSS](https://tailwindcss.com/docs) | Layout, spacing and text sizes |
| [Lucide](https://lucide.dev/icons) | Icons, as classes: `<span class="icon-[lucide--ship] size-5" aria-hidden="true"></span>` |

The same classes work on Hotwire and Vue pages. The theme and plugins are set up in `app/frontend/entrypoints/application.css`. The Iconify plugin for Tailwind provides the icon classes.

## Before building

For anything people see or click, ask whether it is the right thing to build before building it:

1. Who uses it, how often, and what matters most to them?
2. How do similar sites handle it? Look at a few real ones, not only articles.
3. Will it still make sense once the temporary parts of the page are gone?

For a new screen, show rough pictures of two or three options before building, and name the pattern each one uses.

If the choice isn't obvious, record it in the feature's spec, with the reason.

## Rules

- **Colour:** black, white and greys. Use red for errors and anything that isn't allowed, such as a ship that doesn't fit (`text-red-700`), and green for good news: users who are online (`bg-green-600`) and things that are done, such as a placed ship (`text-green-700`, which is dark enough to read as small text). Never rely on the colour alone.
- **Components:** look in daisyUI first, and write your own only if nothing fits.
- **Theme colours:** use names such as `bg-base-100` and `border-base-content`, not `bg-white` or `border-black`, so the theme can change in one place.
- **Buttons:** one `btn-primary` per page or dialog, or one per row in a list, such as "Accept" on each invitation. The others use `btn-outline`.
- **Header:** a light grey bar (`bg-base-200`), without a line under it. The top right is for the user: their name and "Log out", or "Sign up" and "Log in" for visitors. The button in the corner is the one people use most.
- **Pop-ups:** a `<dialog>` with daisyUI's `modal` class, opened by the `dialog` Stimulus controller.
- **Status banner:** the most important message on the match page, in `StatusBanner.vue`. Black when the player has something to do or has won, light grey otherwise. It stays in view while scrolling and keeps its height, so the page doesn't jump.
- **Motion:** only to draw attention to something that has just changed, with `motion-safe:animate-arrive`. `motion-safe` leaves it out for people who have asked their system for less motion.
- **Layout:** one centred column. The match page may be wider.
- **Online status:** a green circle for online and a light grey one for offline. The grey is much lighter than the green, and the circle has a label, so it doesn't rely on colour alone. Put it right before a username, never before a title or a sentence. Use the `users/online_status` partial, or `OnlineStatus.vue` on Vue pages.
- **Text:** the system font. `text-3xl` for the page title, `text-xl` for section titles, normal size for the rest.
- **Icons:** always next to text, or with an `aria-label` when an icon stands alone.

## The grid

Letters go down the side and numbers across the top, as in the boxed game. Our fleet, and letting ships touch, come from that version too. Pen-and-paper versions often put the letters on top.

Show results by shape, not colour, so they work in black and white and for colour-blind players.

| Cell | Looks like |
|---|---|
| Not shot at | Empty |
| Selected | Thick black border |
| Miss | Small dot |
| Hit | Black cell with a white cross |
| Sunk | Black cells with the ship drawn on top, without crosses |
| Latest shot | A corner mark in each corner of the cell, like a target sight |
| Your own ship | Grey |

## Ships

We draw our own ships as SVGs, seen from above and sized to the grid's cells. They stay sharp at any size, rotate easily and add no dependency. They are in `app/frontend/components/ShipDrawing.vue`.

While a ship is being placed, the cells under it show whether it fits:

| Position | Looks like |
|---|---|
| Fits | Solid grey cells |
| Doesn't fit | Light red cells, each with a red dashed outline and a red cross |

## Using other people's artwork

Check the license before adding anything. Prefer CC0, which has no conditions. For licenses that require credit, such as CC BY, add the credit to the README in the same change.

### What we looked at

Checked in December 2026. None of these are used yet.

| Resource | License | Could be used for |
|---|---|---|
| [game-icons.net](https://game-icons.net) | CC BY 3.0, credit required | Side-on icons beside ship names. Has no destroyer. |
| [Sea Warfare set](https://opengameart.org/content/sea-warfare-set-ships-and-more) | CC0 | Reference for our drawings. All five ships from above, but as small, coloured pixel images. |
| Kenney [impact](https://kenney.nl/assets/impact-sounds) and [sci-fi](https://kenney.nl/assets/sci-fi-sounds) sounds | CC0 | Hits, misses and sinkings (V2) |
| Kenney [particle pack](https://kenney.nl/assets/particle-pack) | CC0 | Explosions and smoke (V2) |
| [Hero Patterns](https://heropatterns.com) | CC BY 4.0, credit required | A water texture behind the grid |

### Component libraries

daisyUI won because its classes work on both Hotwire and Vue pages.

| Library | Why not |
|---|---|
| shadcn-vue | Works only in Vue. |
| Flowbite, Preline | Bring their own JavaScript, which would have to work alongside Turbo and Vue. |
| Tailwind alone | Every component would have to be designed from scratch. |
