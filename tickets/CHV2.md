---
id: CHV2
title: Charm view that explains itself
status: doing
deps: 
area: ui
parent: 0.7
human: false
owner: worker-CHV2
since: 2026-11-27T18:04:08
---
## Goal
Owner on the charm view (C): "it shows the buildings as ghosts and the paths are different colours, with a random legend. Does not
show more." Make it explain why: a clear legend (dull / pleasant / lovely with the three colours and one line of what raises
and lowers charm); hovering a path tile in charm view shows its breakdown (+ decor, + water, + variety, + open space,
− same building repeated, − clutter, − litter, − wrecked), from the numbers ParkSim already uses; the ♥ and ~ marks over guests are
large enough to see at normal zoom.
## Acceptance
Test: the breakdown terms add up to the tile's charm. Shots: charm view with the legend; a hovered tile's breakdown. `./gd check`
ok. CHANGELOG Changed line.
