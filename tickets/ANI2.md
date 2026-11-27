---
id: ANI2
title: Animal flow: show only what you can buy, a stocked habitat shows its animals
status: done
deps: FIX1
area: zoo
parent: 0.7
human: false
owner: worker-ANI2
since: 2026-11-27T18:59:24
---
## Goal
From the owner's GATE6 notes:
1. **Don't show what you can't buy.** The habitat picker shows only animals that are unlocked for this fence. Locked ones are
   not greyed in the list any more: they're things to unlock, announced on the level-up card ("New animal: Hornbill").
2. **A stocked habitat shows its animals, not a picker.** Once a habitat has a species, the card shows that species: portrait,
   count (n/4), the needs checklist, comfort and "Buy one more". The picker only appears for an empty habitat.
3. **Nothing goes in before the fence is done** (owner: a bug). While the habitat is a construction site, buying animals and
   placing decor are refused (ParkMap/sim rule, e.g. "Wait until the fence is built"), and the card says so.
One species per habitat stays (owner, 2026-11-27).
## Acceptance
Tests: the picker lists only unlocked animals for the fence; a stocked habitat offers no picker; buying and placing are refused while the habitat is a site. Shots: an empty habitat's
card and a stocked one. `./gd check` ok. CHANGELOG Changed line.

> **review 2026-11-27T18:49:35:** Built: (1) ParkMap.offer(fence) = Animals.picker filtered to unlocked animals; the habitat card's picker uses it, so locked animals aren't shown at all (the level-up card already says 'New animal: X'). (2) A stocked habitat (count>0) hides the picker and shows a portrait of its species, 'n / 4 <Species>s · happy/unhappy', the needs checklist, comfort bar and 'Buy one more · $price'. (3) ParkSim.animal_block/buy_animal/item_block/place_item refuse with 'Wait until the fence is built' while the habitat has a job; main's buy button and zoo_view's decor ghost/click go through the sim (the map-only path stays for visited parks). While it's a site the card says 'Animals and decor go in once the fence is built', the decor buttons are disabled and the buy button shows the reason. Files: scripts/park_map.gd, park_sim.gd, info_card.gd, zoo_view.gd, main.gd, tests/test_animal_flow.gd (new), tests/show_habitat_empty.gd (new showcase), CHANGELOG.md (Changed). ./gd check: all ok, 46 lines, including test_animal_flow. Shots: shots/ANI2-stocked.png (show_habitat_card: portrait, 3 / 4 Red Pandas, checklist, Buy one more · $150) and shots/ANI2-empty.png (empty start habitat at level 2: only Capybara and Red Panda offered, Klipspringer hidden; level-up card shows 'New animal: Capybara'). Not verified: no screenshot of the card during construction (the test covers the refusal only); I didn't click through it by hand. Guesses: any job on the habitat counts as a site, including an extension; the empty-habitat text reads 'No animals for this fence yet' when nothing is unlocked; the bot parks still stock from the full picker (their own data, unchanged).
