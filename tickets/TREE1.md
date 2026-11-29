---
id: TREE1
title: Park tree logic: gate checklist, tiers, nodes, points, two themes
status: done
deps: 
area: progression
parent: 0.8
human: false
owner: worker-TREE1
since: 2026-11-29T09:03:39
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

> **review 2026-11-27T19:47:31:** Built scripts/park_tree.gd (ParkTree, pure RefCounted, no nodes) + tests/test_park_tree.gd. ./gd check: 49/49 ok. No UI, so no screenshot or CHANGELOG line.
WHAT: gate(i,map) for the 5 conditions. 1 = 3 distinct ids at Lv2+. 2 = 6 distinct attraction/shop/decor ids (entrance, path and staff don't count). 3/4/5 are flags the sim doesn't feed yet: note_day(mood) sets good_day at >=70; got_away and caught are plain vars for the sim to set. update(map) opens the gate (it stays open) and climbs tiers whose checklists are met (an open tier stays open; a tier with no nodes never opens, so tier 3 stays shut until TIER3). points(level) = level minus the cost of bought nodes. start/can_start: needs the gate open, max 2 themes, the second only once the first is at tier 2. buy/can_buy: needs the tier open, not owned yet, enough points. drop(t): progress resets, points come back, the theme goes into dropped. frozen(id) is true for a building of a dropped theme that no active theme's bought node builds; restarting the theme thaws it. state()/of() round-trip through SaveGame JSON, and of() drops unknown themes and nodes.
NODE DATA (all Defaults, my guesses). Tier 1 costs 1 per node; tier 2 costs 2-3.
 zoo T1: Zoo Gate(gate/path/shed), Wood-fence Habitat(capybara, red panda, klipspringer), Pond, Snack Cart, Trees & Fountain. T2 check: 3 species, a habitat at comfort 80, a zoo building at Lv2. T2: Glass Habitat(otter, platypus) 2, Wall Habitat(takin) 2, Aviary(puffin, hornbill, shoebill) 3, Hot Dogs & Burgers 2.
 festival T1: Arch(+boardwalk, shed), Bandstand, Picnic Lawn, Food Truck & Stalls, Lanterns & Lights. T2 check: 3 different stalls, 6 lanterns/lights, a bandstand at Lv2. T2: Stage 3, Big Grill 2, Taco Truck & Food Hall 2, Juice Bar & Tea Tent 2, Waffles & Cake 2.
 cinema T1: Ticket Booth(+carpet, shed), Screen Room, Popcorn, Posters & Palms. T2 check: 2 screen rooms, 4 posters/palms, popcorn at Lv2. T2: Big Screen 3, Candy Bar & Lobby Cafe 2.
 amusement T1: Ticket Arch(+path, shed), Teacups, Churro Cart, Balloons & Bunting. T2 check: 2 teacups, 6 balloons/bunting, churro at Lv2. T2: Ferris Wheel 2, Coaster 3, Sweet Stall & Parlour 2.
 conference T1: Registration Desk(+carpet, shed), Booth, Coffee Bar, Plants & Banners. T2 check: 3 booths, 4 plants/banners, coffee at Lv2. T2: Main Stage 3, Expo Stand & Pavilion 2.
 Every T3 is empty (TIER3).
A test checks that every node id is a real building, that every theme catalog building sits in some node, and that every animal is in a zoo node.
GUESSES: (1) Design example 'a level-2 aviary' for zoo T2 is impossible, because the aviary is itself a T2 node. I used 'a zoo building at Lv2' (snack, pond, fountain, tree) instead. (2) Size variants are separate ids in each theme's tier-2 node; upgrades still follow ParkLevel building_level, which the design keeps on park level. (3) ParkLevel.UNLOCKS is NOT edited yet. Its fences and animals now also live in the zoo nodes, but removing them before TREE3 wires the build bar would leave no way to unlock them. TREE3 should drop them from UNLOCKS. (4) The start park's gate, path and shed don't count for gate 2.
NOT VERIFIED: nothing feeds note_day/got_away/caught from the sim yet, and nothing calls update(). No ticket owns that wiring: TREE2 is the UI, TREE3 the bar. It needs a ticket or a line added to TREE3.

> **owner 2026-11-29, review:** zoo tier 2's third condition is "a habitat at level 2" (not the worker's "a zoo building at Lv2").
Points vs costs: at max level 10 you can finish cinema/conference (cost 9) and ~70% of zoo, not "about half" as the design says.
Accepted as Default; tune in a playtest once TREE2/TREE3 are playable. TREE3 should remove the fences/animals from ParkLevel.UNLOCKS.
