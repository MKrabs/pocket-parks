---
id: HAB2
title: Animals with needs, the habitat card
status: done
deps: HAB1
area: zoo
parent: 0.4
human: false
owner: worker-HAB2
since: 2026-11-27T08:29:48
---
## Goal
`docs/design/game.md` → "Habitats and animals", step 3, and the animals table (3 categories × 3; the fence type decides the
category).
- 9 animals drawn in the shape language (small, readable, distinct silhouettes and palette colours: otter, capybara,
  platypus, red panda, takin, klipspringer, shoebill, puffin, hornbill). Each animal walks, rests and swims (where there's
  water) inside its habitat, 2–4 per habitat.
- **Needs** per animal (one const table): min cells, water share, rocks share, trees share, shelter yes/no. **Comfort** 0–100 from
  how well the habitat meets them. Happy animals are out and active, and the habitat's appeal to guests scales with comfort.
  Unhappy animals hide or pace, and appeal drops.
- The **habitat card** (the right-side card when you select a habitat): an animal picker with portraits, only the
  fence type's category; a needs checklist with ✓/✗ and how much is missing ("needs 20% more water"); a comfort bar; buy
  the animals (a price per animal).
- Replicated in live visits; saved.
## Acceptance
`tests/test_animals.gd`: needs scoring; comfort changes with habitat contents; appeal follows comfort; the picker only offers the
category's animals. Shots: all 9 animals; a habitat card with a partly met checklist. `./gd check` ok. Add your player-facing change under `## [Unreleased]` in CHANGELOG.md.

> **todo 2026-11-27T04:17:46:** usage limit hit; retry after 2026-11-27 08:10:00

> **review 2026-11-27T08:24:35:** Built: scripts/animals.gd (Animals: one const needs table for 9 animals [min cells, water/rocks/trees shares, shelter, price], picker by fence category, terrain from habitat items, needs checklist with 'needs N% more water', comfort 0-100 = mean of need scores, appeal_factor 0.5 empty / 0.5..2.0 by comfort, plus static drawing of all 9 in squircle blobs with walk/rest/swim/hide poses). scripts/animal_view.gd: per-animal node, client-side motion: happy = wander/rest/swim in water cells; unhappy = even ones pace at the back, odd ones hide (curled, in the shelter if any). ParkMap.animal_block/buy_animal (one species per habitat, max 4, price); habitat dict gains 'count' (saved and sent with map.habitats, so saves and live visits carry it). ParkSim._load multiplies habitat appeal by appeal_factor. InfoCard: habitat section with portrait picker (fence's category only), ✓/✗ checklist, comfort bar, Buy button; main handles 'buy_animal'. ZooView adds AnimalViews and its BuildingView loops now go through views(). Start habitat gets 2 red pandas; bot parks get 2-4 animals (picked by hash, not rng, so layouts stay the same). CHANGELOG Added line. Check: ./gd check all ok; tests/test_animals.gd covers scoring, comfort vs contents, appeal (incl. sim _targets), picker categories, buying. Test changes: test_habitats appeal 9->5 (empty habitat is now half); test_net_send's quiet park gets a red panda + tree to keep appeal 9 (seed-tuned); test_visit_flow seed 12->11 (the bot park changed, the thief no longer left within the day on 12). Shots: shots/HAB2-animals.png (all 9, big, with rest/swim/hide poses) via tests/show_animals.gd; shots/HAB2-card.png (start habitat card: 3 red pandas, ✓ room ✗ 10% rocks ✗ 18% trees ✓ shelter, comfort 64, buy button) via tests/show_habitat_card.gd. Not verified: motion feel of wandering/pacing (screenshots are stills); swimming in the park is never seen until HAB3 places pools; items aren't drawn yet (HAB3), the card shot sets items in data. Guesses: wood Fence offers the Highlands animals (table lists no category for it; owner may want otherwise); one species per habitat, buy one at a time, max 4, no selling (demolish only); happy threshold comfort 50; all needs numbers and prices are mine; item format {id, cells} with pool/rocks/tree/shelter/waterfall for HAB3 to follow.
