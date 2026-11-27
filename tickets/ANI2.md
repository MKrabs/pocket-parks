---
id: ANI2
title: Animal flow: show only what you can buy, a stocked habitat shows its animals
status: doing
deps: FIX1
area: zoo
parent: 0.7
human: false
owner: worker-ANI2
since: 2026-11-27T18:43:57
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
