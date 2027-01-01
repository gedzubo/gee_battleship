# Sink ships

Status: ready-for-agent
Blocked by: 01

## Why

Sinking is the only time a player learns what they hit, and it changes where they shoot next.

## Done when

- [ ] When every cell of a ship is hit, its name and position appear on the shooter's page
- [ ] A hit on a ship that isn't sunk says nothing about which ship it is, also in the page data
- [ ] A list under each grid shows which ships are left and which are sunk, without relying on colour
- [ ] `bin/ci` passes
