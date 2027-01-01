# Sink ships

Status: resolved
Blocked by: 01

## Why

Sinking is the only time a player learns what they hit, and it changes where they shoot next.

## Done when

- [x] When every cell of a ship is hit, its name and position appear on the shooter's page
- [x] A hit on a ship that isn't sunk says nothing about which ship it is, also in the page data
- [x] A list under each grid shows which ships are left and which are sunk, without relying on colour
- [x] `bin/ci` passes
