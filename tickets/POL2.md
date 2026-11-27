---
id: POL2
title: Simulation edge cases from reviews
status: done
deps: PRG2
area: sim
parent: 0.5
human: false
owner: worker-POL2
since: 2026-11-27T09:18:01
---
## Goal
Fix the known simplifications (they're marked `ponytail:` in the code):
1. **People still inside a park when its day ends disappear without settling** (`park_sim.gd` new_day). Settle them as if they
   left: guest shares and carried loot go to their senders.
2. **Builders walk in a straight line across grass and buildings.** Path them along paths where possible (fall back to straight
   lines on open ground).
3. **The janitor picks the nearest litter by grid distance, not by walking distance.** Use path distance.
4. **The fence category mapping:** the design says Wall = highlands, but a plain wood Fence also offers the highland animals.
   Keep Fence offering a small "starter" set (one animal from each category that suits open ground: capybara, red panda,
   klipspringer), and the specialist fences the full category. Update the habitat card and tests.
## Acceptance
A test per item. `./gd check` ok. Add lines to CHANGELOG.md.

> **review 2026-11-27T09:06:40:** Built all 4 items, all in scripts/park_sim.gd and scripts/animals.gd. (1) In new_day, everyone still inside is settled through _settle before guests are cleared, so sent guests pay their share and loot/blueprints reach the sender. Test: tests/test_actors.gd. (2) Builders now walk via _builder_route: onto the nearest path tile, along the path with A*, then off to the site. If that is no shorter than going straight (near sites, no paths, no route), they walk in a straight line. The routes are kept in a private _routes dict that is cleared when the map changes, so builders dicts in save/net are unchanged. Tests: tests/test_construction.gd checks the route and that a builder stays on the y=7 path. I raised 'walks home after' from 3 s to 6 s because the path detour takes longer. (3) The janitor picks litter by A* walk distance within reach, and skips spots whose grid distance is already too far. Test: a loop in tests/test_park_sim.gd. (4) Animals.STARTER = capybara, red panda, klipspringer for the plain fence. 'fence' was removed from FENCE_CATEGORY. Test in tests/test_animals.gd. The habitat card already filters by picker(), so only its header comment changed. CHANGELOG has 3 Changed lines and 1 Fixed line. ./gd check: all ok. Screenshot shots/POL2.png: the start park looks normal and the fence habitat still has red pandas. Not verified: how builder walking looks in motion. Guesses: the 'path is shorter' rule; a builder also routes via paths for short hops when that is shorter (the shed-to-neighbour walk now goes via the path); at park level 1 a plain fence offers only the red panda unlocked (capybara opens at 2, klipspringer at 3), shown greyed as before; the gate queue is not settled at day end because those people never got inside.
