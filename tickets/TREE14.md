---
id: TREE14
title: Theme chapters v2: design festival, cinema, amusement, conference properly + ~4 more theme missions so 0.8 earns ~25 ✦
status: done
deps: TREE7
area: progression
parent: 0.8
human: false
owner: worker-TREE14
since: 2026-11-30T11:13:58
---
## Goal
Owner, 2026-11-30 (TREE7 review): TREE7 gives 21 ✦ at 0.8 (spec ~25) because the zoo has 2 missions, not ~6. Add theme
missions (zoo first, then each theme) until earnable ≈ 25, and replace the other 4 themes' simple tier-1/tier-2 chains
(ParkTree.SIMPLE) with real chapters like the zoo. Keep the no-soft-lock and budget tests green; print the new numbers.

> **review 2026-11-30T10:52:00:** Built: the four other themes now have real chapters in ParkTree.DATA, shaped like the zoo, and ParkTree.SIMPLE plus its loop are gone. Each theme: gate (1) -> first attraction (1) -> a 2-star node that needs park_spec -> signature (3 stars + $2,000 + an old tier-2 check, needs all of that node and the decor node (1)), so the far end costs 8 stars. Side buy nodes (stalls/snacks/food upgrades) sit off the gate. Each theme has 6 stars of missions: two 3-mission chains, or a 2-chain plus a root. They are free (no stars or money), built from the old tier checklists. Signatures: Stage (needs bandstand lv2), Big Screen (popcorn lv2), Coaster (Ferris wheel lv2), Main Stage (coffee bar lv2). The zoo gets 4 more missions: 5 species and 8 trees/fountains/ponds (both after 3 species), 4 habitats -> a habitat at level 2 (after comfort 80). Files: scripts/park_tree.gd, tests/test_tree_model.gd. The budget test now checks every theme: far end = 8, missions = 6, earnable = 25.
./gd check: all ok. Numbers printed: levels 9, ch. 1 2, Your park 8 (far end 11); zoo/festival/cinema/amusement/conference each have 6 mission stars and a far end of 8, so 25 stars can be earned with any one theme. No soft-lock in 200 random walks still holds. Every theme building still sits in some node.
Not verified: no tree screen exists yet, so no screenshot. Whether these quest numbers are fun is untested.
Guesses: the node ids, names and quest counts (12 posters, 15 balloons, 3 coffee bars...). Missions are allowed to ask for buildings that a bought node unlocks (e.g. 'A pavilion at level 2'); in the graph they stay free, the same as the zoo's comfort quest. Branch out is untouched (TREE15 owns it). Heads-up for TREE15: cinema has only 2 attractions, so its Branch out quest '3 different attractions' can never be met.
Demo: logic only. Example: pick the cinema. Claiming the far end costs cinema_booth 1 + cinema_room 1 + cinema_lobby 2 (after park_spec) + cinema_decor 1 + cinema_big 3 (+$2,000, a popcorn stand at lv2) = 8 stars. Its missions pay 2 screens, 4 screens, a screen at lv2, 4 posters/palms, 12 posters/palms and 3 snacks = 6. With 9 from levels, 2 from ch. 1 and 8 from Your park, that makes 25.

> **owner 2026-11-30 (review):** Missions that need the signature (festival "4 attractions" → Stage, amusement
> "3 rides" → Coaster) stay: a late reward is fine. Themes don't have to fit one mold: a theme may play around its
> name (events, variants, other rooms), and its Branch out quest should fit what that theme has, not force
> "3 attractions" (TREE16). Merged before TREE15; TREE15 redoes its parent change on the new DATA.
