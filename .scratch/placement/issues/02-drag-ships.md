# Drag ships

Status: ready-for-agent
Blocked by: 01

## Why

Dragging is the most natural way to place a ship with a mouse.

## Notes

- Use pointer events, and the same placement logic as clicking.
- Keep the part of the ship that was grabbed under the pointer, also after rotating.
- Handle a drag that ends outside the window or is interrupted.
- A press without movement is still a click.

## Done when

- [ ] Ships can be dragged from the tray to the grid, around the grid, and back to the tray
- [ ] R rotates a ship mid-drag
- [ ] A ship dropped where it doesn't fit returns to where it came from
- [ ] Clicking still works as before
- [ ] `bin/ci` passes
