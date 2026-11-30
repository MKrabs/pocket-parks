---
id: TREE7
title: Tree model v2: chapters, node graph, states, claim, park points, refunds (pure logic)
status: review
deps: 
area: progression
parent: 0.8
human: false
owner: worker-TREE7
since: 2026-11-30T01:34:19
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

> **review 2026-11-30T01:34:19:** Built the park tree v2 model in scripts/park_tree.gd. It's pure logic and replaces the gate/tier model. Its contract names are kept: nodes()/node(id) return {chapter, kind, name, parents, all, quests, points, money, after, gets, icon, badge}, plus state_of, needs_done, claim, points, chapters, finished, drop_theme, cap(key), note_level, state/of. Also added: pick_theme(t), picks(), themes(), note(kind, v) for the new fact quests, and frozen(id) kept. Data: chapter 1, Your park and the zoo as in the spec. Kind is derived: a node with quests is 'do', any other is 'buy'.
Files: scripts/park_tree.gd (rewrite), scripts/park_sim.gd (the per-second update passes the sim so chapter 1's goal quests and the money mirror work; load_map stays map-only so a reload doesn't change the tree), tests/test_tree_model.gd (new), tests/test_tree_feed.gd (moved to the new API), tests/test_park_tree.gd (removed: the gate and tiers are gone; its met() and node-data checks moved over).
./gd check: all ok. Budget printed by the test: far end of Your park 11, of the zoo 8, earnable 21 at 0.8 (levels 9 + chapter 1 2 + Your park 8 + zoo 2). That's short of the spec's ~25 because the spec lists only 2 zoo missions, not ~6; the test accepts 20-30. Soft-lock test: 200 random walks with random drops and re-picks. I checked that it catches a fault: when I hung the zoo missions off a paid node, 76 of 200 walks failed.
Guesses (implementation): (1) Map quests latch once met; facts (mood_day, strolls, guests_day, fines, sent, visited, hired, book = best value noted) and the caught/got_away bools are read live. Integration still has to call note() for strolls/guests_day/fines/sent/visited/hired/book: nothing feeds those yet. (2) Money: the tree keeps a cash mirror from update(map, sim), and claim(id, sim) takes ✦/money from the sim and pays money/XP into it. (3) 'Rewards once' covers ✦/money/XP only. Capabilities, builds, chapters and theme picks follow what is currently claimed, so a re-picked theme can earn its second-theme pick again. (4) The zoo missions (3 species, comfort 80) are roots of the zoo chapter, not children of the habitat. Otherwise the soft-lock rule breaks: with 0 ✦ left after the gate, they'd be unreachable. Branch out hangs off 3 species. (5) The pond is folded into 'Trees, Fountain & Pond' (the spec doesn't place it). (6) finished(ch) for chapters after the first: a claimed node with parents and no children, not counting picker nodes. Otherwise Choose a theme would finish Your park. (7) Your park's specialties node takes cap specialties from 0 to 1. ParkLevel's base is 1; integration has to reconcile them. (8) 'Name your park' on the first chapter-1 node isn't a get, it pays only the $100. (9) Old 2026-11-27 tree saves load as a fresh tree; only caught/got_away are kept.
Follow-up needed: festival, cinema, amusement and conference chapters are their old tier-1 + tier-2 nodes chained simply (first node = root, the rest hang off it, tier 2 carries the old checklist as quests), plus a generated Branch out mission. A ticket should design them properly.
Not wired (as the ticket says): caps, the UI, Goals/UNLOCKS untouched.
Demo: logic only. Example: fresh tree → claim the 6 chapter-1 nodes = 2 ✦ and Your park opens. park_types + park_mood +2 = 4. Building level 2 −1, 2nd shed −1 (−$300: sim 1000→700), Specialties −1 = 1. Catch +1, send +1, got away +1 = 4. Choose a theme −1 = 3, pick the zoo. Zoo gate, snacks: 1. note_level(4) +3 = 4. Wood habitat −1, wall −2 = 1. Missions +2 = 3. drop_theme('zoo') refunds 5 = 8. Re-pick and claim 3 species again: still 8.

> **owner 2026-11-30 (review):** Budget of 21 ✦ accepted for now; more theme missions → TREE14. Branch out goes after
> Wood-fence Habitat → TREE15. Worker's other guesses (zoo missions as roots, pond in the garden node, rewards-once for
> ✦/$/XP only, finished() rule) accepted.
