---
id: CHV2
title: Charm view that explains itself
status: done
deps: 
area: ui
parent: 0.7
human: false
owner: worker-CHV2
since: 2026-11-27T18:43:43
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

> **review 2026-11-27T18:08:53:** Built: ParkSim.charm_terms(cell) returns the 8 named terms (decor, water, variety, open space, same building repeated, clutter, litter, wrecked) and _charm_of is now clamp(sum of them), so the numbers are the ones the sim already used, not a copy. CharmView legend is now a card: 'Charm view · C' + dull/pleasant/lovely dots with words + two lines on what raises/lowers charm + 'Hover a path to see why.' In charm view, hovering a path tile shows 'Path: dull (-0.46)' plus each non-zero term as '+ 0.08 decor' / '− 0.45 same building repeated' (main.gd _hover → CharmView.breakdown). ♥/~ stroll puffs are drawn 1.8x bigger (feedback.gd STROLL_MARK). Files: scripts/park_sim.gd, scripts/charm_view.gd, scripts/feedback.gd, main.gd, tests/test_charm.gd (terms sum to charm on 3 tiles, every term appears, the breakdown text lists only non-zero terms), tests/show_charm.gd (warps the mouse onto a path and no longer opens the stand card), CHANGELOG Changed. ./gd check: all 41 ok. Shot shots/CHV2.png (./gd shot shots/CHV2.png 3 res://tests/show_charm.gd): one frame shows both the legend card at the top and a hovered path's breakdown (0.08 + 0.16 − 0.45 − 0.25 = −0.46), plus a bigger ♥ and ~. Not verified: how the hover feels with a real mouse; a tile whose raw sum goes past ±1 shows terms that add up to more than the clamped value (rare). Guesses: legend wording, the 1.8x mark size, the term labels, and terms under 0.005 are hidden.
