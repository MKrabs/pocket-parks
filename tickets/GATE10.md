---
id: GATE10
title: Owner plays the tree and judges how it feels
status: todo
deps: TF1, TF2, TF3, TF4, TF5, TF6, TF7, TF8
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
- [ ] The selected node glows red and stands out (TF8)
- [ ] The card doesn't feel empty or imposing; the "Needs" section has a better name

**Claims off screen (TF2)**
- [ ] Claiming a node whose children are off screen zooms out to show them, then returns

**Claim star (TF7)**
- [ ] Claiming sends a star that grows, flies a curvy path (turns, sometimes a loop), spins faster in curves, and lands in the ✦

**Chapter end (TF3)**
- [ ] Finishing chapter 1 has a moment: glow, text, the ribbon gets its crown, then chapter 2

**Scroll (TF4)**
- [ ] The current ribbon stands out; hovering grows ribbons like a dock
- [ ] There's an obvious way to close the scroll

**Bugs and shows (TF5, TF6)**
- [ ] The stalled Fountain card's Specialties link opens the tree on the first click
- [ ] Building a second gate doesn't finish "Repair the gate"
- [ ] Show scripts can be watched: no name dialog, time to see each change

**Not this bundle:** node titles (TREE21, the owner writes them), frozen building card (TREE19, waits on themes).
