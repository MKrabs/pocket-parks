---
id: GATE10
title: Owner plays the tree and judges how it feels
status: todo
deps: TF1, TF2, TF3, TF4, TF5, TF6
area: decision
parent: tree
human: true
owner: 
since: 
---
## Goal
Close the `tree` bundle. Done when: claims, chapter ends, cards and ribbons feel right to the owner. Then
`./tix done GATE10` and `./tix close`. New notes go to the Inbox in tickets/BUNDLES.md.

## Checklist
Fresh park: `mv ~/.local/share/godot/app_userdata/"Pocket Parks"/park.json{,.bak}; ./gd run`

**Card (TF1)**
- [ ] A node card opens softly and closes with an animation
- [ ] Unpinning animates the pin out
- [ ] The card doesn't feel empty or imposing; the "Needs" section has a better name

**Claims off screen (TF2)**
- [ ] Claiming a node whose children are off screen zooms out to show them, then returns

**Chapter end (TF3)**
- [ ] Finishing chapter 1 has a moment: glow, text, the ribbon gets its crown, then chapter 2

**Scroll (TF4)**
- [ ] The current ribbon stands out; hovering grows ribbons like a dock
- [ ] There's an obvious way to close the scroll

**Bugs and shows (TF5, TF6)**
- [ ] The stalled Fountain card's Specialties link opens the tree on the first click
- [ ] Building a second gate doesn't finish "Repair the gate"
- [ ] Show scripts can be watched: no name dialog, time to see each change

**Not this bundle:** node titles (TREE21, the owner writes them), the claim star (to talk about first),
frozen building card (TREE19, waits on themes).
