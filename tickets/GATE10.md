---
id: GATE10
title: Owner plays the tree and judges how it feels
status: done
deps: TF1, TF2, TF3, TF4, TF5, TF6, TF7, TF8, TF9
area: decision
parent: tree
human: true
owner: 
since: 2026-12-11T16:57:04
---
## Goal
Close the `tree` bundle. Done when: claims, chapter ends, cards and ribbons feel right to the owner. Then
`./tix done GATE10` and `./tix close`. New notes go to the Inbox in tickets/BUNDLES.md.

## Checklist
Fresh park: `mv ~/.local/share/godot/app_userdata/"Pocket Parks"/park.json{,.bak}; ./gd run`

**Card (TF1)**
- [x] A node card opens softly and closes with an animation
- [x] Unpinning animates the pin out
- [x] The selected node glows red and stands out (TF8)
- [x] The card doesn't feel empty or imposing; the "Needs" section has a better name

**Claims off screen (TF2)**
- [x] Claiming a node whose children are off screen zooms out to show them, then returns

**Claim star (TF7)**
- [x] Claiming sends a star that grows, flies a curvy path (turns, sometimes a loop), spins faster in curves, and lands in the ✦

**Chapter end (TF3)**
- [x] Finishing chapter 1 has a moment: glow, text, the ribbon gets its crown, then chapter 2

**Scroll (TF4)**
- [x] The current ribbon stands out; hovering grows ribbons like a dock (owner: ok as the colour version: grey to colour on hover, no grow)
- [x] There's an obvious way to close the scroll

**Bugs and shows (TF5, TF6)**
- [x] The stalled Fountain card's Specialties link opens the tree on the first click
- [x] Building a second gate doesn't finish "Repair the gate" (owner: ok on test_goals, not played)
- [x] Show scripts can be watched: no name dialog, time to see each change

**Showcase (TF9, temporary)**
- [x] The park name in the top-left is in your colour, readable, and follows a colour change
- [x] Known: it's temporary; after the showcase, delete the `# TEMP showcase` line in hud.gd (owner: keep it for good; TEMP mark removed)

**Not this bundle:** node titles (TREE21, the owner writes them), frozen building card (TREE19, waits on themes).

> **done 2026-12-11T16:57:04:** Claims, chapter end, cards and ribbons feel right.
