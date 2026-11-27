---
id: NEU1
title: The neutral park: a basic theme pack new parks start in
status: done
deps: ONB1
area: world
parent: 0.7
human: false
owner: worker-NEU1
since: 2026-11-27T18:43:43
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

> **review 2026-11-27T18:13:56:** Built the neutral park pack scripts/themes/park.gd (ParkTheme): park_gate, park_path, park_tree, park_bench, park_pond, park_cart/park_kiosk/park_cafe (size family), park_shed. No habitats. Registered first in Buildings.themes(), so T cycles park→zoo→festival→cinema→amusement→conference. main.gd: the run-down _seed switches to Buildings.use('park') and maps SEED ids through SEED_PARK. The full seed that tests and shots use stays zoo. F9 no longer forces zoo, because its reload goes through the run-down seed. visit.gd: bot offers leave out 'park', so bot parks keep the real themes. park_sim BUILD_SECONDS: park_pond is 40 s like pond. Tests: test_first_start checks the new start is in park with only park-pack ids, that switching to zoo keeps get_def working for them and changes the bar, and that the save's theme is 'park'. test_themes expects six themes. test_visit_flow: every theme except park comes up on offer. Added tests/show_park.gd. ./gd check: all ok. Shots: shots/NEU1.png shows the run-down start in the park pack (wrecked gate with its pin, sand path with gaps, pond, trees, green-roofed shed, bar shows Park Gate/Path). shots/NEU1-pack.png shows all nine pack buildings side by side. Guesses: I chose a bench over a fountain. The look is stone/moss/wood/sand, and the path uses SAND because STONE was too close to the colour of unowned land. Not verified: pressing T and F9 live in a window. HUD name still says 'Pocket Zoo' (default name, ONB naming goal's job). CHANGELOG line added.
