---
id: NEU1
title: The neutral park: a basic theme pack new parks start in
status: todo
deps: ONB1
area: world
parent: 0.7
human: false
owner: 
since: 
---
## Goal
`docs/design/game.md` → "First start", the neutral park. A new theme pack `scripts/themes/park.gd` (registered in
`Buildings.themes()`): gate, path, tree, a bench or fountain, pond, snack cart (with its size variants), builder shed. Plain
park look, no theme flavour, no habitats; ids unique across themes (e.g. `park_gate`), so they keep drawing after a switch.
ONB1's run-down start uses this pack and `Buildings.use("park")`; F9 starts in it too. Bot parks and existing saves keep
their themes. The theme cycle key T includes it.
## Acceptance
Tests: a new start is in the park theme with only park-pack buildings; switching theme keeps the placed park buildings
(get_def still finds them); a save round trip keeps the theme. Shot of the run-down neutral start, and the pack's buildings
side by side. `./gd check` ok. CHANGELOG line.
