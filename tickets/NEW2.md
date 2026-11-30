---
id: NEW2
title: Missions count only what you build after they appear
status: todo
deps: NEW1
area: sim
parent: ch1
human: false
owner: 
since: 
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
