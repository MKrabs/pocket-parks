---
id: NEW2
title: Missions count only what you build after they appear
status: done
deps: NEW1
area: sim
parent: ch1
human: false
owner: worker-NEW2
since: 2026-12-01T22:58:18
---
## Goal
From GATE7 bug 4. Missions complete from things already in the park: "Plant a tree beside a path" is done with
nothing done (the start map has trees by paths), a second gate counts, "Build a snack cart" counts the existing stand.
**Default (owner took defaults 2026-11-30):** a build mission counts only buildings placed after its node opened.
Applies to chapter 1's goals and to build quests in other chapters ("6 different building types", "3 different
buildings at level 2", theme quests). Missions about the day (mood, guests) are unchanged.
"Repair the gate" stays as it is (the gate is there, broken, on purpose).

## Acceptance
- Tests: on the start map, the tree, snack cart and second-gate missions are not met until the player builds one;
  after building one they are. A save/load in between keeps the count right.
- Existing parks: a mission already claimed stays claimed.

## Guesses allowed
How to remember "built after" (a baseline count when the node opens, a build stamp, ...). Pick the simplest that
survives a save. Deps on NEW1 only to keep park_tree.gd merges apart.

> **review 2026-12-01T21:43:41:** Built: build missions now count only buildings placed after their node opened. When a mission node first shows as open/claimable, ParkTree.update() saves the origins of every building already on the map in before[id]. That set is saved with the tree (state/of) and cleared on claim and on drop_theme. ParkTree.met() (types/count/level/leveled) and Goals.done() goals 2 (snack: a shop on a path) and 4 (decor by a path) skip those origins. claim(id, sim) now runs update() right away, so a node it opens notes the map before the player can build anything. Locked nodes no longer latch quests ahead of time, which was the other half of the bug. Unchanged: repair, connect and open goals, species/comfort quests, and the fact missions (mood, guests, ...). Files: scripts/park_tree.gd, scripts/goals.gd, tests/test_built_after.gd (new), tests/show_built_after.gd (new), tests/test_tree_model.gd and tests/test_tree_feed.gd (changed to the new rule: two checks asserted the old latching), CHANGELOG.md. ./gd check: every line ok. test_built_after covers the start map with a cart and a tree already by the path: snack and tree stay open through a save/load and become claimable after a new one is built; Variety (6 types) ignores the types already there and counts 6 new ones across a save; an old save with no 'before' keeps its claimed missions claimed. Screenshots: at 2 s the 'A tree by the path' pin has an empty dot while a tree already stands by the path; at 6 s a new tree site is beside the path and the pin glows with a filled dot. Not verified: real mouse play. Guesses: (1) I read 'second gate' as the gate goals. The ticket says Repair stays as is, so a new gate still counts for it (sim._entrance picks any open gate); say if that should change too. (2) A building is identified by its origin. A habitat re-painted to a new origin counts as new, and a building torn down and rebuilt on the same origin doesn't. (3) An old save's open nodes take their snapshot on load, so unclaimed progress from before (not yet latched) has to be built again; quests already latched stay. Frame: mean 0.42 ms, worst 0.66 ms (show_built_after)
Demo: ./gd demo res://tests/show_built_after.gd (the 'A tree by the path' pin stays empty with the old tree by the path; at 3 s a new tree goes up next to the cart and the pin glows)

**Owner 2026-12-01 (review):** approved. Old saves losing unfinished build-mission progress is OK. A second gate finishing "Repair the gate" goes to the Inbox, not this ticket.
