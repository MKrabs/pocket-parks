---
id: TREE7
title: Tree model v2: chapters, node graph, states, claim, park points, refunds (pure logic)
status: doing
deps: 
area: progression
parent: 0.8
human: false
owner: worker-TREE7
since: 2026-11-30T01:16:17
---
## Goal
Spec: docs/design/game.md → "The park tree" (redesigned 2026-11-30). Read it first. Replace the tier/gate model in scripts/park_tree.gd with the node graph. Pure logic, no nodes, no UI.
## Contract (other tickets build against this; keep these names)
- Node data: `id -> {chapter, kind: "do"|"buy", parents: Array[String], all: bool (true = needs all parents, false = any),
  quests: Array (the existing met() condition dicts + text; add kinds you need: mood_day, strolls, guests_day, fines, caught,
  got_away, sent, visited, hired), points: int, money: int, after: Array[String] (cross-chapter node ids), gets: Array of
  {type: "points"|"money"|"xp"|"build"|"animal"|"cap"|"chapter"|"theme_pick", ...}, icon: String, badge: String}`.
- `ParkTree.state_of(id) -> String`: one of "hidden", "locked", "open", "claimable", "claimed" (meanings in the spec).
- `needs_done(id) -> Vector2i` (done, total) over quests + resources + after (parents don't count).
- `claim(id) -> bool`, `points` (✦ balance), `chapters() -> Array` in opening order, `finished(chapter) -> bool`,
  `drop_theme(t)` (refunds every ✦ spent in it), rewards paid once per park ever, `state()`/`of()` save round trip.
- Data for chapter 1 (A fresh start), chapter 2 (Your park) and the zoo chapter, as in the spec. Leave the other 4 themes'
  chapters as their current tier-1 + tier-2 nodes chained simply (a follow-up fills them in properly; name it in the handoff).
## Notes
- Keep the existing feeds working (note_day, escaped/seen_escape, caught, update(map)); they now complete quests.
- Don't remove ParkLevel.UNLOCKS or goals.gd yet, and don't wire caps into the game: that's the integration ticket. Add
  `cap(key) -> int` on the tree (building_level, sheds, specialties, plots, variants) so integration can switch over.
- Level-ups give 1 ✦: add `note_level(lv)` (idempotent per level).
## Acceptance
Tests (tests/test_tree_model.gd): each state transition, any vs all parents, cross-chapter after, claim spends and pays,
rewards once after drop + re-pick, drop refunds all ✦, the **no soft-lock invariant** (from a fresh park, walking only
claimable nodes in any order, a ✦-earning node is always reachable without spending), and the **budget**: cheapest path to
the far end of Your park = 11, of the zoo = 8, total earnable ✦ at 0.8 ≈ 25 (print the actual numbers). Save round trip.
./gd check ok. No UI, no changelog line.
