---
id: PRG2
title: Unlocks by park level: animals, fences, variants
status: done
deps: HAB3, PRG1, VAR1, TH1, TH2, TH3
area: progression
parent: 0.5
human: false
owner: worker-PRG2
since: 2026-11-27T08:59:44
---
## Goal
Extend `ParkLevel.UNLOCKS`, so the park level gates the new content: fence types (Fence at 1, Glass at 2, Wall at 3, Net at 4),
animals (one per category at the start, the rest spread over levels 2–8), variants (the 2×1 at level 2, the 2×2 at level 4).
- Locked items show in the bar or picker greyed, with "Unlocks at park level N" (they don't disappear), and the level-up card
  lists what each level unlocked.
## Acceptance
`tests/test_unlocks.gd`: every gate applies and opens at its level. Shot of the level-up card listing new content. `./gd check` ok. Add your player-facing change under `## [Unreleased]` in CHANGELOG.md.

> **review 2026-11-27T08:57:45:** Built: ParkLevel.UNLOCKS now has 'variants' (cap on size index: 2x1 at Lv2, 2x2 at Lv4), 'fences' (Glass 2, Wall 3, Net 4; Fence and festival hedge open from the start) and 'animals' lists. New ParkLevel.opens(key,name), building_opens(id); describe() lists the new lines on the level-up card. ParkMap.opens_at(id) gates can_place/can_paint; animal_block says 'Unlocks at park level N'. Build bar greys locked items as 'Name / Unlocks at park level N' (chevrons still step back to an open variant; disabled style got the family margins so chevrons don't overlap text). Habitat picker: locked animals at 45% alpha with tooltip, still pickable to read needs; Buy button shows the unlock text. Bot parks get max xp so they keep building everything. Files: scripts/park_level.gd, park_map.gd, build_bar.gd, info_card.gd, bot_park.gd; tests/test_unlocks.gd (new), tests/show_unlocks.gd (new bar showcase); test_animals/test_habitat_items/test_variants set max xp; test_park_level card lines updated; CHANGELOG Unreleased. ./gd check: all ok. Shots: show_level_up at Lv4 lists 'Bigger buildings: the 2x2 size / Net habitats / New animal: Hornbill'; show_unlocks shows the bar with 'Habitat · Glass / Unlocks at park level 2' greyed. Not verified: the greyed picker in a live card (no shot), click feel. Guesses: animal schedule start = otter, red panda, puffin; Lv2 capybara, 3 klipspringer, 4 hornbill, 5 platypus, 6 takin, 8 shoebill (water/birds starters can't be housed until Glass/Net open). Bot parks ignore gates.
