---
id: TREE1
title: Park tree logic: gate checklist, tiers, nodes, points, two themes
status: todo
deps: 
area: progression
parent: 0.8
human: false
owner: 
since: 2026-11-27T19:15:49
---
## Goal
`docs/design/game.md` → "The park tree". Pure logic in `scripts/park_tree.gd` (no nodes), saved with the park:
the 5 gate conditions (track what the sim doesn't yet: a sent thief's loot delivered, a catch in your park, a day's average
mood), per-theme 3 tiers with their checklists, nodes with costs, tree points (one per park level), max 2 themes, the second
only once the first is at tier 2, dropping a theme (its buildings stay but are frozen: no new ones, no upgrades; progress resets).
Node data per theme: tier 1 = the theme's basic buildings; tier 2 = its variants, upgrades and (zoo) the fences and animals that
`ParkLevel.UNLOCKS` gates today, moved here; tier 3: leave empty (designed later, TIER3). Write the node lists and tier
checklists for all 5 themes yourself, list them in the handoff. No UI in this ticket.
## Acceptance
`tests/test_park_tree.gd`: each gate condition, tier opening, points, a node buy, the two-theme rule, drop = frozen, save round
trip. `./gd check` ok.

> **todo 2026-11-27T19:15:49:** paused by the owner (offline); unfinished work is uncommitted in this worktree: read git status and continue from it
