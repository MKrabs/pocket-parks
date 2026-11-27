---
id: ANI2
title: Animal flow: show only what you can buy, a stocked habitat shows its animals
status: todo
deps: FIX1
area: zoo
parent: 0.7
human: false
owner: 
since: 
---
## Goal
From the owner's GATE6 notes:
1. **Don't show what you can't buy.** The habitat picker shows only animals that are unlocked for this fence. Locked ones are
   not greyed in the list any more: they're things to unlock, announced on the level-up card ("New animal: Hornbill").
2. **A stocked habitat shows its animals, not a picker.** Once a habitat has a species, the card shows that species: portrait,
   count (n/4), the needs checklist, comfort and "Buy one more". The picker only appears for an empty habitat.
Default kept: one species per habitat (the owner asked about mixed habitats; that's an open question in GATE6).
## Acceptance
Tests: the picker lists only unlocked animals for the fence; a stocked habitat offers no picker. Shots: an empty habitat's
card and a stocked one. `./gd check` ok. CHANGELOG Changed line.
