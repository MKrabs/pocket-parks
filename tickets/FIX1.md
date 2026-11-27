---
id: FIX1
title: Habitat fixes: animals stay inside, animals follow pause, ghost centred on the cursor
status: doing
deps: 
area: zoo
parent: 0.7
human: false
owner: worker-FIX1
since: 2026-11-27T18:04:10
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
