---
id: FIX1
title: Habitat fixes: animals stay inside, animals follow pause, ghost centred on the cursor
status: done
deps: 
area: zoo
parent: 0.7
human: false
owner: worker-FIX1
since: 2026-11-27T18:43:43
---
## Goal
From the owner's GATE6 notes:
1. **Animals leave non-convex habitats.** In a U shape they walk from tip to tip outside the fence: `AnimalView` moves in a
   straight line to any target cell. Walk cell to cell through the habitat's own cells (a BFS/A* over `cells`), so every step
   stays inside.
2. **Pause doesn't stop animals.** `AnimalView._process` uses frame delta. Scale its motion by the game speed (0 when
   paused, ×2/×3 on fast), the same way walkers follow the sim.
3. **The placing ghost hangs from its top corner.** For anything bigger than 1×1 (buildings, decor items, rotated), anchor the
   footprint so the cursor sits in its middle, not on the origin cell. The click places what the ghost shows.
## Acceptance
Tests: a U-shaped habitat, an animal's whole route stays in its cells; motion is 0 at speed 0; the anchored origin for a 2×2
and a rotated 2×1 puts the cursor cell inside the footprint's middle. `./gd check` ok. CHANGELOG Fixed lines. Not visible in a
still: say so for the motion items.

> **review 2026-11-27T18:10:15:** Built: (1) AnimalView.route() = 4-neighbour BFS over the habitat's cells; wandering animals now walk cell centre to cell centre along it (AnimalView._go), so every segment stays inside, U/L shapes included. (2) static AnimalView.speed scales _process delta; main._process sets it to hud.speed (1 while visiting). Speed 0 returns early, so animals freeze mid-step (animation too). (3) ParkMap.anchor(id, cell, rot) = cell - size/2; ZooView.update_ghost and on_click both use it, so the click places what the ghost shows (buildings and habitat items). Files: scripts/animal_view.gd, scripts/park_map.gd, scripts/zoo_view.gd, main.gd, tests/test_habitat_fixes.gd (new: U route, 4000 frames never outside the U, paused = no motion, x3 = 3x distance, anchors for 2x2 / 2x1 / rotated 2x1 / 1x1), tests/show_ghost_anchor.gd (new showcase), test_variants.gd + show_construction.gd adjusted to the anchored position, CHANGELOG 3 Fixed lines. ./gd check: all ok. Screenshot shots/FIX1.png (show_ghost_anchor): pond ghost with the lit hovered tile at its front cell, footprint around the cursor instead of hanging below it. Not verified: motion fixes (pause/fast, U walking) aren't visible in a still, covered by tests only; mouse feel of the anchor. Guesses: even sides have no middle cell, so the cursor takes the cell just past the middle (2x2: origin+(1,1), the front cell); unhappy pacers and hiders unchanged (they already stay on adjacent cells).
